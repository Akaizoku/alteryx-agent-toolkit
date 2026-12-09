#!/usr/bin/env python3
"""
Generate an Alteryx Designer Desktop workflow template (.yxtd) compliant with
Alteryx Brand Guidelines (July 2026).

Supports:
- Dark (Slate #1E1E1E) and Light (Dove #F0F0F0) neutral banner themes
- Official brand accents: Ocean (#006FE5), Orchid (#F569FF), Sunflower (#FFC500),
  Mint (#00F2A2), and 45-degree Sunrise gradient (#FFC500 -> #F569FF)
- Monochrome alteryx wordmark (Snow #FFFFFF on Slate; Slate #1E1E1E on Dove)
  with >= 1x 'x'-height clear space on all sides
- Inter (primary brand typeface) and Arial (sanctioned Latin fallback)
- 8px modular spacing system and 12-column (1200px) canvas layout
- Standard (Banner + Title + Description + stage ToolContainers) and
  Banner-Only layouts

Works out of the box on Windows via .NET System.Drawing (when Pillow is not
installed) or cross-platform via Pillow (PIL).
"""

from __future__ import annotations

import argparse
import base64
import getpass
import io
import math
import os
import subprocess
import sys
import uuid
from pathlib import Path
from xml.sax.saxutils import escape as xml_escape

BRAND_COLORS = {
    "snow": (255, 255, 255),
    "dove": (240, 240, 240),
    "slate": (30, 30, 30),
    "slate90": (42, 42, 42),
    "ocean": (0, 111, 229),
    "orchid": (245, 105, 255),
    "sunflower": (255, 197, 0),
    "mint": (0, 242, 162),
}

DEFAULT_STAGES = [
    "Data input",
    "Data preparation",
    "Data transformation",
    "Data formatting",
    "Data output",
]


def _find_font_path(font_family: str, bold: bool = True) -> str | None:
    """Locate a TrueType font file on Windows, macOS, or Linux."""
    candidates: list[str] = []
    if font_family.lower() == "inter":
        candidates.extend(
            [
                "Inter-Bold.ttf" if bold else "Inter-Regular.ttf",
                "InterVariable.ttf",
                "Inter.ttf",
            ]
        )
    candidates.extend(
        [
            "arialbd.ttf" if bold else "arial.ttf",
            "Arial Bold.ttf" if bold else "Arial.ttf",
            "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf",
        ]
    )

    search_dirs = [
        Path(os.environ.get("WINDIR", r"C:\Windows")) / "Fonts",
        Path.home() / "AppData" / "Local" / "Microsoft" / "Windows" / "Fonts",
        Path("/Library/Fonts"),
        Path.home() / "Library" / "Fonts",
        Path("/usr/share/fonts"),
        Path.home() / ".local" / "share" / "fonts",
    ]
    for d in search_dirs:
        if not d.exists():
            continue
        for c in candidates:
            p = d / c
            if p.exists():
                return str(p)
    return None


def _render_images_pillow(
    name: str,
    theme: str,
    accent: str,
    font_family: str,
    tagline: str,
    logo_path: Path,
    client_logo_path: str = "",
    tint_client_logo: bool = False,
) -> tuple[str, str]:
    """Render 1920x96 BG_Image and 160x82 TemplateImage using Pillow (PIL)."""
    from PIL import Image, ImageDraw, ImageFont

    is_dark = theme == "dark"
    bg_rgb = BRAND_COLORS["slate"] if is_dark else BRAND_COLORS["dove"]
    logo_rgb = BRAND_COLORS["snow"] if is_dark else BRAND_COLORS["slate"]
    shape1 = (42, 42, 42, 255) if is_dark else (226, 226, 226, 255)
    shape2 = (51, 51, 51, 255) if is_dark else (214, 214, 214, 255)
    dot_rgba = (255, 255, 255, 95) if is_dark else (30, 30, 30, 80)
    line_rgba = (240, 240, 240, 150) if is_dark else (30, 30, 30, 130)

    accent_key = accent.lower()
    if accent_key == "ocean":
        block_rgb = BRAND_COLORS["ocean"]
        text_rgb = BRAND_COLORS["snow"]
    elif accent_key in ("orchid", "sunflower", "mint"):
        block_rgb = BRAND_COLORS[accent_key]
        text_rgb = BRAND_COLORS["slate"]
    else:  # sunrise
        block_rgb = BRAND_COLORS["ocean"]
        text_rgb = BRAND_COLORS["slate"]

    def make_sunrise_gradient(w: int, h: int) -> Image.Image:
        c1 = BRAND_COLORS["sunflower"]
        c2 = BRAND_COLORS["orchid"]
        grad = Image.new("RGBA", (w, h))
        px = grad.load()
        denom = max(1.0, float(w + h - 2))
        for y in range(h):
            for x in range(w):
                t = (x + (h - 1 - y)) / denom
                r = int(round(c1[0] + (c2[0] - c1[0]) * t))
                g = int(round(c1[1] + (c2[1] - c1[1]) * t))
                b = int(round(c1[2] + (c2[2] - c1[2]) * t))
                px[x, y] = (r, g, b, 255)
        return grad

    # 1. 1920x96 Header Banner
    banner = Image.new("RGBA", (1920, 96), (*bg_rgb, 255))
    draw = ImageDraw.Draw(banner)

    # Tinted monochrome wordmark
    raw_logo = Image.open(logo_path).convert("RGBA")
    logo_h = 40
    logo_w = int(round(raw_logo.width * (logo_h / raw_logo.height)))
    resized_logo = raw_logo.resize((logo_w, logo_h), Image.Resampling.LANCZOS)
    r_ch, g_ch, b_ch, a_ch = resized_logo.split()
    solid = Image.new("RGBA", (logo_w, logo_h), (*logo_rgb, 255))
    banner.paste(solid, (40, 28), mask=a_ch)

    bold_font_path = _find_font_path(font_family, bold=True)
    reg_font_path = _find_font_path(font_family, bold=False)

    has_client_logo = bool(client_logo_path and client_logo_path.strip())
    has_tagline = bool(tagline and tagline.strip())

    if has_client_logo or has_tagline:
        pipe_x = 40 + logo_w + 24
        draw.line([(pipe_x, 28), (pipe_x, 68)], fill=(*logo_rgb, 140), width=2)
        cursor_x = pipe_x + 24

        if has_client_logo:
            c_path = Path(client_logo_path)
            if not c_path.exists():
                raise FileNotFoundError(f"Client logo asset not found at: {c_path}")
            if c_path.suffix.lower() == ".svg":
                raise ValueError(
                    f"client_logo must be a raster image (transparent PNG recommended), not SVG: {c_path}"
                )
            raw_client = Image.open(c_path).convert("RGBA")
            scale = min(40.0 / raw_client.height, 200.0 / raw_client.width)
            c_w = max(1, int(round(raw_client.width * scale)))
            c_h = max(1, int(round(raw_client.height * scale)))
            resized_client = raw_client.resize((c_w, c_h), Image.Resampling.LANCZOS)
            c_y = int(round((96 - c_h) / 2))
            if tint_client_logo:
                _, _, _, c_a = resized_client.split()
                c_solid = Image.new("RGBA", (c_w, c_h), (*logo_rgb, 255))
                banner.paste(c_solid, (cursor_x, c_y), mask=c_a)
            else:
                banner.paste(resized_client, (cursor_x, c_y), mask=resized_client)
            cursor_x += c_w + 16

        if has_tagline:
            tag_size = 22 if has_client_logo else 18
            chosen_font_path = bold_font_path if has_client_logo else reg_font_path
            tag_font = (
                ImageFont.truetype(chosen_font_path, tag_size)
                if chosen_font_path
                else ImageFont.load_default()
            )
            draw.text(
                (cursor_x, 48),
                tagline,
                fill=(*logo_rgb, 235),
                font=tag_font,
                anchor="lm",
            )

    # Geometric shapes & 8px data grid
    draw.pieslice([960, -32, 1120, 128], start=-90, end=90, fill=shape1)
    draw.polygon([(1120, 8), (1192, 48), (1120, 88)], fill=shape1)
    draw.polygon([(1176, 8), (1248, 48), (1176, 88)], fill=shape2)

    for gx in range(848, 945, 8):
        for gy in range(16, 81, 8):
            draw.ellipse([gx - 1.5, gy - 1.5, gx + 1.5, gy + 1.5], fill=dot_rgba)
    for gx in range(1248, 1305, 8):
        for gy in range(16, 65, 8):
            draw.ellipse([gx - 1.5, gy - 1.5, gx + 1.5, gy + 1.5], fill=dot_rgba)

    draw.line([(920, 48), (992, 48)], fill=line_rgba, width=2)
    draw.line([(982, 38), (992, 48)], fill=line_rgba, width=2)
    draw.line([(982, 58), (992, 48)], fill=line_rgba, width=2)

    # Category Block (1312, 16, w=608, h=64)
    if accent_key == "sunrise":
        banner.paste(make_sunrise_gradient(608, 64), (1312, 16))
        draw.rectangle([1264, 72, 1360, 84], fill=(*BRAND_COLORS["ocean"], 255))
    else:
        draw.rectangle([1312, 16, 1920, 80], fill=(*block_rgb, 255))
        banner.paste(make_sunrise_gradient(96, 12), (1264, 72))

    font_size = 34
    if len(name) > 22:
        font_size = 27
    elif len(name) > 18:
        font_size = 30
    elif len(name) > 15:
        font_size = 32
    title_font = (
        ImageFont.truetype(bold_font_path, font_size)
        if bold_font_path
        else ImageFont.load_default()
    )
    draw.text(
        (1616, 48),
        name,
        fill=(*text_rgb, 255),
        font=title_font,
        anchor="mm",
    )

    buf_banner = io.BytesIO()
    banner.save(buf_banner, format="PNG")
    bg_b64 = base64.b64encode(buf_banner.getvalue()).decode("ascii")

    # 2. 160x82 Gallery Thumbnail
    thumb = Image.new("RGBA", (160, 82), (*bg_rgb, 255))
    tdraw = ImageDraw.Draw(thumb)
    for gx in range(4, 141, 6):
        for gy in range(24, 61, 6):
            tdraw.ellipse([gx - 0.8, gy - 0.8, gx + 0.8, gy + 0.8], fill=dot_rgba)

    if accent_key == "sunrise":
        thumb.paste(make_sunrise_gradient(150, 24), (10, 30))
        tdraw.rectangle([0, 50, 22, 55], fill=(*BRAND_COLORS["ocean"], 255))
    else:
        tdraw.rectangle([10, 30, 160, 54], fill=(*block_rgb, 255))
        thumb.paste(make_sunrise_gradient(22, 5), (0, 50))

    t_font_size = 12
    if len(name) > 22:
        t_font_size = 9
    elif len(name) > 18:
        t_font_size = 10
    elif len(name) > 15:
        t_font_size = 11
    t_font = (
        ImageFont.truetype(bold_font_path, t_font_size)
        if bold_font_path
        else ImageFont.load_default()
    )
    tdraw.text(
        (85, 42),
        name,
        fill=(*text_rgb, 255),
        font=t_font,
        anchor="mm",
    )

    buf_thumb = io.BytesIO()
    thumb.save(buf_thumb, format="PNG")
    thumb_b64 = base64.b64encode(buf_thumb.getvalue()).decode("ascii")

    return bg_b64, thumb_b64


def _build_yxtd_xml(
    name: str,
    file_name: str,
    layout: str,
    theme: str,
    font: str,
    title: str,
    description: str,
    template_description: str,
    owner: str,
    company: str,
    copyright_year: str,
    stages: list[str],
    container_border: str,
    yxmd_ver: str,
    bg_image_b64: str,
    template_image_b64: str,
) -> str:
    is_dark = theme == "dark"
    fill_r, fill_g, fill_b = (30, 30, 30) if is_dark else (240, 240, 240)
    banner_tc = (
        '<TextColor name="White" />'
        if is_dark
        else '<TextColor r="30" g="30" b="30" />'
    )
    stroke_hex = "#006FE5" if container_border == "ocean" else "#1E1E1E"
    fill_hex = "#F0F0F0"

    nodes_parts: list[str] = [
        f"""    <Node ToolID="1">
      <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
        <Position x="56" y="56" width="1200" height="60" />
      </GuiSettings>
      <Properties>
        <Configuration>
          <Text />
          <Font name="{xml_escape(font)}" size="20.25" style="1" />
          {banner_tc}
          <FillColor r="{fill_r}" g="{fill_g}" b="{fill_b}" />
          <Shape shape="0" />
          <Justification Justification="4" />
          <BG_Image>{bg_image_b64}</BG_Image>
        </Configuration>
        <Annotation DisplayMode="0">
          <Name />
          <DefaultAnnotationText />
          <Left value="False" />
        </Annotation>
      </Properties>
    </Node>"""
    ]

    if layout == "standard":
        nodes_parts.append(
            f"""    <Node ToolID="2">
      <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
        <Position x="56" y="128" width="1200" height="40" />
      </GuiSettings>
      <Properties>
        <Configuration>
          <Text>{xml_escape(title)}</Text>
          <Font name="{xml_escape(font)}" size="24" style="1" />
          <TextColor r="30" g="30" b="30" />
          <FillColor name="White" />
          <Shape shape="3" />
          <Justification Justification="3" />
        </Configuration>
        <Annotation DisplayMode="0">
          <Name />
          <DefaultAnnotationText />
          <Left value="False" />
        </Annotation>
      </Properties>
    </Node>
    <Node ToolID="3">
      <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
        <Position x="56" y="176" width="1200" height="24" />
      </GuiSettings>
      <Properties>
        <Configuration>
          <Text>{xml_escape(description)}</Text>
          <Font name="{xml_escape(font)}" size="9.75" style="0" />
          <TextColor r="30" g="30" b="30" />
          <FillColor name="White" />
          <Shape shape="3" />
          <Justification Justification="3" />
        </Configuration>
        <Annotation DisplayMode="0">
          <Name />
          <DefaultAnnotationText />
          <Left value="False" />
        </Annotation>
      </Properties>
    </Node>"""
        )

        if stages == DEFAULT_STAGES:
            stage_specs = [
                (4, 5, 6, "Data input", "Data ingestion", 56, 216, 168, 376),
                (9, 7, 8, "Data preparation", "Data preparation", 248, 216, 288, 376),
                (12, 10, 11, "Data formatting", "Data formatting", 856, 216, 208, 376),
                (15, 13, 14, "Data transformation", "Data transformation", 560, 216, 272, 376),
                (18, 16, 17, "Data output", "Data output", 1088, 216, 168, 376),
            ]
        else:
            n = len(stages)
            gutter = 24
            avail_w = 1200 - gutter * (n - 1)
            base_w = int(math.floor((avail_w / n) / 8.0) * 8)
            rem_w = avail_w - (base_w * n)
            cur_x = 56
            next_tid = 4
            stage_specs = []
            for st_name in stages:
                extra = 8 if rem_w >= 8 else 0
                if rem_w >= 8:
                    rem_w -= 8
                w = base_w + extra
                stage_specs.append(
                    (next_tid, next_tid + 1, next_tid + 2, st_name, st_name, cur_x, 216, w, 376)
                )
                cur_x += w + gutter
                next_tid += 3

        for tid, c1, c2, cap, ann, sx, sy, sw, sh in stage_specs:
            c1x, c1y = sx + 24, sy + 48
            c2x, c2y = sx + sw - 36, sy + sh - 36
            nodes_parts.append(
                f"""    <Node ToolID="{tid}">
      <GuiSettings Plugin="AlteryxGuiToolkit.ToolContainer.ToolContainer">
        <Position x="{sx}" y="{sy}" width="{sw}" height="{sh}" />
      </GuiSettings>
      <Properties>
        <Configuration>
          <Caption>{xml_escape(cap)}</Caption>
          <Style TextColor="{stroke_hex}" FillColor="{fill_hex}" BorderColor="{stroke_hex}" Transparency="25" Margin="24" />
          <Disabled value="False" />
          <Folded value="False" />
        </Configuration>
        <Annotation DisplayMode="0">
          <Name />
          <AnnotationText>{xml_escape(ann)}</AnnotationText>
          <DefaultAnnotationText />
          <Left value="False" />
        </Annotation>
      </Properties>
      <ChildNodes>
        <Node ToolID="{c1}">
          <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
            <Position x="{c1x}" y="{c1y}" width="12" height="12" />
          </GuiSettings>
          <Properties>
            <Configuration>
              <Text><![CDATA[ ]]></Text>
              <Font name="{xml_escape(font)}" size="8.25" style="0" />
              <TextColor r="30" g="30" b="30" />
              <FillColor name="White" />
              <Shape shape="3" />
              <Justification Justification="4" />
            </Configuration>
            <Annotation DisplayMode="0">
              <Name />
              <DefaultAnnotationText />
              <Left value="False" />
            </Annotation>
          </Properties>
        </Node>
        <Node ToolID="{c2}">
          <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
            <Position x="{c2x}" y="{c2y}" width="12" height="12" />
          </GuiSettings>
          <Properties>
            <Configuration>
              <Text><![CDATA[ ]]></Text>
              <Font name="{xml_escape(font)}" size="8.25" style="0" />
              <TextColor r="30" g="30" b="30" />
              <FillColor name="White" />
              <Shape shape="3" />
              <Justification Justification="4" />
            </Configuration>
            <Annotation DisplayMode="0">
              <Name />
              <DefaultAnnotationText />
              <Left value="False" />
            </Annotation>
          </Properties>
        </Node>
      </ChildNodes>
    </Node>"""
            )

    nodes_str = "\n".join(nodes_parts)
    wf_id = str(uuid.uuid4())
    orig_id = str(uuid.uuid4())

    return f"""<?xml version="1.0" encoding="UTF-8"?>
<AlteryxDocument yxmdVer="{xml_escape(yxmd_ver)}" RunE2="T">
  <Nodes>
{nodes_str}
  </Nodes>
  <Connections />
  <Properties>
    <Memory default="True" />
    <GlobalRecordLimit value="0" />
    <TempFiles default="True" />
    <Annotation on="True" includeToolName="False" />
    <ConvErrorLimit value="10" />
    <ConvErrorLimit_Stop value="False" />
    <CancelOnError value="False" />
    <DisableBrowse value="False" />
    <EnablePerformanceProfiling value="False" />
    <RunWithE2 value="True" />
    <PredictiveToolsCodePage value="1252" />
    <DisableAllOutput value="False" />
    <ShowAllMacroMessages value="False" />
    <ShowConnectionStatusIsOn value="True" />
    <ShowConnectionStatusOnlyWhenRunning value="True" />
    <ZoomLevel value="0" />
    <LayoutType>Horizontal</LayoutType>
    <IsTemplate value="True" />
    <MetaInfo>
      <NameIsFileName value="True" />
      <Name>{xml_escape(name)}</Name>
      <Description />
      <RootToolName />
      <ToolVersion />
      <ToolInDb value="False" />
      <CategoryName />
      <SearchTags />
      <Author />
      <Company>{xml_escape(company)}</Company>
      <Copyright>{xml_escape(copyright_year)}</Copyright>
      <DescriptionLink actual="" displayed="" />
      <Example>
        <Description />
        <File />
      </Example>
      <WorkflowId value="{wf_id}" />
      <Telemetry>
        <PreviousWorkflowId value="{orig_id}" />
        <OriginWorkflowId value="{orig_id}" />
      </Telemetry>
      <PlatformWorkflowId value="" />
    </MetaInfo>
    <Template>
      <Owner>{xml_escape(owner)}</Owner>
      <FileName>{xml_escape(file_name)}</FileName>
      <TemplateImage>{template_image_b64}</TemplateImage>
      <Description>{xml_escape(template_description)}</Description>
    </Template>
    <Events>
      <Enabled value="True" />
    </Events>
  </Properties>
</AlteryxDocument>
"""


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Generate an Alteryx Designer Desktop workflow template (.yxtd) following Alteryx Brand Guidelines."
    )
    parser.add_argument(
        "--name",
        "-n",
        required=True,
        help="Category or banner label displayed on the header banner and gallery thumbnail.",
    )
    parser.add_argument(
        "--output",
        "-o",
        default="",
        help="Output .yxtd file path or directory (defaults to ./<Name>.yxtd).",
    )
    parser.add_argument(
        "--layout",
        choices=["standard", "banner-only"],
        default="standard",
        help="Template layout: 'standard' (Banner + Title + Description + stage ToolContainers) or 'banner-only'.",
    )
    parser.add_argument(
        "--theme",
        choices=["dark", "light"],
        default="dark",
        help="Neutral banner canvas: 'dark' (Slate #1E1E1E + Snow wordmark) or 'light' (Dove #F0F0F0 + Slate wordmark).",
    )
    parser.add_argument(
        "--accent",
        choices=["ocean", "sunrise", "orchid", "sunflower", "mint"],
        default="ocean",
        help="Accent color for the banner category block (default: ocean #006FE5).",
    )
    parser.add_argument(
        "--font",
        choices=["Inter", "Arial"],
        default="Inter",
        help="Typeface for .yxtd XML nodes and banner text: 'Inter' (primary brand font) or 'Arial' (fallback).",
    )
    parser.add_argument(
        "--title",
        default="Title",
        help="Default text inside the Title TextBox (Node 2).",
    )
    parser.add_argument(
        "--description",
        default="Description",
        help="Default text inside the Description TextBox (Node 3).",
    )
    parser.add_argument(
        "--template-description",
        default="",
        help="Template gallery description under <Properties><Template><Description>.",
    )
    parser.add_argument(
        "--owner",
        default="",
        help="Template owner metadata under <Properties><Template><Owner> (defaults to current OS username, fallback: 'Alteryx').",
    )
    parser.add_argument(
        "--company",
        default="Alteryx",
        help="Company metadata under <MetaInfo><Company>.",
    )
    parser.add_argument(
        "--copyright",
        dest="copyright_year",
        default="2026",
        help="Copyright year under <MetaInfo><Copyright>.",
    )
    parser.add_argument(
        "--tagline",
        default="",
        help="Optional tagline rendered in a brand text lockup ('alteryx | <tagline>') on the banner.",
    )
    parser.add_argument(
        "--stages",
        default=",".join(DEFAULT_STAGES),
        help="Comma-separated list of ToolContainer captions for the 'standard' layout.",
    )
    parser.add_argument(
        "--container-border",
        choices=["slate", "ocean"],
        default="slate",
        help="Border and caption color for ToolContainers on Dove (#F0F0F0) fill.",
    )
    parser.add_argument(
        "--yxmd-ver",
        default="2024.1",
        help="Alteryx document version attribute on <AlteryxDocument>.",
    )
    parser.add_argument(
        "--client-logo",
        default="",
        help="Optional path to a transparent PNG customer logo/emblem rendered next to the '|' divider.",
    )
    parser.add_argument(
        "--tint-client-logo",
        action="store_true",
        help="Tint non-transparent pixels of --client-logo monochrome to match the banner wordmark color.",
    )

    args = parser.parse_args()

    out_path = Path(args.output) if args.output else Path.cwd() / f"{args.name}.yxtd"
    if out_path.exists() and out_path.is_dir():
        out_path = out_path / f"{args.name}.yxtd"

    tmpl_desc = (
        args.template_description
        if args.template_description
        else f"{args.name} workflow template with banner"
    )
    owner = args.owner.strip()
    if not owner:
        try:
            owner = getpass.getuser().strip()
        except Exception:
            owner = ""
    if not owner:
        owner = (os.environ.get("USERNAME") or os.environ.get("USER") or "Alteryx").strip() or "Alteryx"
    stages = [s.strip() for s in args.stages.split(",") if s.strip()]

    script_dir = Path(__file__).resolve().parent
    logo_path = script_dir.parent / "assets" / "alteryx-wordmark.png"
    ps_script = script_dir / "New-AlteryxWorkflowTemplate.ps1"

    # Try Pillow first; on Windows without Pillow installed, delegate to the bundled PowerShell/.NET script
    has_pillow = False
    try:
        import PIL  # noqa: F401

        has_pillow = True
    except ImportError:
        has_pillow = False

    if not has_pillow and sys.platform == "win32" and ps_script.exists():
        cmd = [
            "powershell",
            "-NoProfile",
            "-ExecutionPolicy",
            "Bypass",
            "-File",
            str(ps_script),
            "-Name",
            args.name,
            "-OutputPath",
            str(out_path),
            "-Layout",
            args.layout,
            "-Theme",
            args.theme,
            "-Accent",
            args.accent,
            "-Font",
            args.font,
            "-Title",
            args.title,
            "-Description",
            args.description,
            "-TemplateDescription",
            tmpl_desc,
            "-Owner",
            owner,
            "-Company",
            args.company,
            "-Copyright",
            args.copyright_year,
            "-Tagline",
            args.tagline,
            "-Stages",
            ",".join(stages),
            "-ContainerBorder",
            args.container_border,
            "-YxmdVer",
            args.yxmd_ver,
        ]
        if args.client_logo:
            cmd.extend(["-ClientLogoPath", args.client_logo])
        if args.tint_client_logo:
            cmd.append("-TintClientLogo")
        res = subprocess.run(cmd, capture_output=True, text=True, check=False)
        if res.returncode != 0:
            sys.stderr.write(res.stderr or res.stdout)
            return res.returncode
        print(res.stdout.strip())
        return 0

    if not has_pillow:
        sys.stderr.write(
            "Error: Pillow (PIL) is required on non-Windows platforms. Install with: pip install Pillow\n"
        )
        return 1

    bg_b64, thumb_b64 = _render_images_pillow(
        name=args.name,
        theme=args.theme,
        accent=args.accent,
        font_family=args.font,
        tagline=args.tagline,
        logo_path=logo_path,
        client_logo_path=args.client_logo,
        tint_client_logo=args.tint_client_logo,
    )

    xml_content = _build_yxtd_xml(
        name=args.name,
        file_name=out_path.name,
        layout=args.layout,
        theme=args.theme,
        font=args.font,
        title=args.title,
        description=args.description,
        template_description=tmpl_desc,
        owner=owner,
        company=args.company,
        copyright_year=args.copyright_year,
        stages=stages,
        container_border=args.container_border,
        yxmd_ver=args.yxmd_ver,
        bg_image_b64=bg_b64,
        template_image_b64=thumb_b64,
    )

    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(xml_content, encoding="utf-8")
    print(
        f"Generated Alteryx workflow template: {out_path} (Layout={args.layout}, Theme={args.theme}, Accent={args.accent}, Font={args.font})"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
