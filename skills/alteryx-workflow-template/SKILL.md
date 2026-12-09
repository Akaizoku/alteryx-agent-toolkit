---
name: alteryx-workflow-template
description: >-
  Generate and customize Alteryx Designer Desktop workflow templates (.yxtd)
  with embedded base64 PNG header banners (BG_Image), template gallery
  thumbnails (TemplateImage), title/description headers, and 8px-grid stage
  ToolContainers compliant with official Alteryx Brand Guidelines.
---

# Alteryx Workflow Template Skill

Create, customize, and validate **Alteryx Designer Desktop workflow templates (`.yxtd`)** that match the canonical Alteryx banner + stage container architecture while strictly adhering to **[Alteryx Brand Guidelines (July 2026)](https://brand.alteryx.com/guidelines/guide/ae8b19ba-f328-4cd8-885c-dc55f7e93517/page/c68b6bff-b9ed-4c0b-9ec4-ac9e146f58b1)** (also available via the `/alteryx-brand-guidelines` skill).

When the `/alteryx-brand-guidelines` skill is installed, apply its rules alongside this skill for any custom copy, color pairings, or visual extensions.

---

## Reference Map

| If the task involves… | Read |
|:---|:---|
| Applying brand colors, gradients, wordmark clear space, `Inter`/`Arial` typography, shapes, or CODE voice to a template | `references/brand-styling.md` |
| Inspecting or hand-editing `.yxtd` XML structure, 8px modular coordinates, child spacer `TextBox` nodes, `<MetaInfo>`, or `<Template>` tags | `references/yxtd-schema.md` |
| Generating `.yxtd` files with rendered `1920×96` `BG_Image` and `160×82` `TemplateImage` base64 PNGs | Bundled scripts in `scripts/` (see below) |

---

## Quick Start — Generating a `.yxtd` Workflow Template

Always prefer running one of the bundled generator scripts rather than hand-crafting base64 PNGs. Both scripts render pixel-accurate `1920×96` (`BG_Image`) and `160×82` (`TemplateImage`) PNGs using the bundled monochrome `alteryx` wordmark (`assets/alteryx-wordmark.png`) and write a complete, UTF-8 `.yxtd` file.

### Option A: PowerShell (`scripts/New-AlteryxWorkflowTemplate.ps1`)

Uses `.NET` `System.Drawing` (built into Windows PowerShell / PowerShell 7 on Windows):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<skill-dir>/scripts/New-AlteryxWorkflowTemplate.ps1" `
  -Name "Advanced Analytics" `
  -OutputPath "./templates/Advanced Analytics.yxtd" `
  -Layout "standard" `
  -Theme "dark" `
  -Accent "ocean" `
  -Font "Inter"
```

### Option B: Python (`scripts/generate_template.py`)

Uses `Pillow` (`PIL`) when available, or automatically delegates to `New-AlteryxWorkflowTemplate.ps1` on Windows when `Pillow` is not installed:

```bash
python "<skill-dir>/scripts/generate_template.py" \
  --name "Advanced Analytics" \
  --output "./templates/Advanced Analytics.yxtd" \
  --layout standard \
  --theme dark \
  --accent ocean \
  --font Inter
```

### Supported CLI Options (Both Scripts)

| PowerShell Parameter | Python Flag | Values / Default | Purpose |
|:---|:---|:---|:---|
| `-Name` | `--name`, `-n` | Required string | Category/domain label rendered in the banner & thumbnail, and `<MetaInfo><Name>` |
| `-OutputPath` | `--output`, `-o` | `./<Name>.yxtd` | Output `.yxtd` file path or destination directory |
| `-Layout` | `--layout` | `standard` (default), `banner-only` | `standard`: Banner + Title + Description + stage `ToolContainer`s; `banner-only`: Header Banner `TextBox` only (like `Live Demo.yxtd`) |
| `-Theme` | `--theme` | `dark` (default), `light` | `dark`: `Slate #1E1E1E` base + `Snow #FFFFFF` wordmark; `light`: `Dove #F0F0F0` base + `Slate #1E1E1E` wordmark |
| `-Accent` | `--accent` | `ocean` (default), `sunrise`, `orchid`, `sunflower`, `mint` | Fill color/gradient of the right-hand category block (`ocean` uses a 45° `Sunrise` corner accent bar; `sunrise` uses an `Ocean` corner bar) |
| `-Font` | `--font` | `Inter` (default), `Arial` | Primary brand typeface (`Inter`) or sanctioned Latin fallback (`Arial`) |
| `-Title` | `--title` | `"Title"` | Default heading text in Node 2 (`Header 1`, 24pt Bold `Slate #1E1E1E`) |
| `-Description` | `--description` | `"Description"` | Default body text in Node 3 (`Body`, 9.75pt Regular `Slate #1E1E1E`) |
| `-TemplateDescription` | `--template-description` | `"<Name> workflow template with banner"` | Gallery description in `<Properties><Template><Description>` |
| `-Tagline` | `--tagline` | `""` (optional) | Optional brand text lockup (`alteryx \| <Tagline>`) next to the wordmark |
| `-ClientLogoPath` | `--client-logo` | `""` (optional) | Optional transparent PNG customer logo/emblem rendered right of the `\|` divider (`alteryx \| [Logo] <Tagline>`) |
| `-TintClientLogo` | `--tint-client-logo` | `false` (switch) | Tint non-transparent pixels of the customer logo monochrome to match the banner wordmark (`Snow` on dark, `Slate` on light) |
| `-Stages` | `--stages` | `"Data input,Data preparation,Data transformation,Data formatting,Data output"` | Stage `ToolContainer` captions (automatically snapped to the 8px grid across `1200px` with `24px` gutters) |
| `-ContainerBorder` | `--container-border` | `slate` (default), `ocean` | Border & caption color for `Dove #F0F0F0` stage containers (`#1E1E1E` or `#006FE5`) |
| `-Owner` | `--owner` | Current OS username (fallback: `"Alteryx"`) | `<Properties><Template><Owner>` |
| `-Company` | `--company` | `"Alteryx"` | `<MetaInfo><Company>` |
| `-Copyright` | `--copyright` | `"2026"` | `<MetaInfo><Copyright>` |

---

## Core Brand Guidelines Guardrails for `.yxtd` Templates

Every generated or edited `.yxtd` workflow template **must** follow these rules:

1. **Neutral Canvas (~75% share) + Controlled Accents:**
   - **Snow (`#FFFFFF`)** — Designer canvas and Title/Description `TextBox` fill.
   - **Dove (`#F0F0F0`)** — Light banner background (`--theme light`) and stage `ToolContainer` fill (`FillColor="#F0F0F0"`).
   - **Slate (`#1E1E1E`, `r="30" g="30" b="30"`)** — Dark banner background (`--theme dark`), Title/Description text color, and default `ToolContainer` caption & border (`#1E1E1E`).
   - **Ocean (`#006FE5`)** — Lead accent color for the banner category block (with `Snow #FFFFFF` text).
   - **Secondary Accents (`Orchid #F569FF`, `Sunflower #FFC500`, `Mint #00F2A2`)** — Always paired with `Slate #1E1E1E` text when used as a category block fill. Never call Orchid "Violet".
   - **Sunrise Gradient (`#FFC500` → `#F569FF` at 45°)** — Used sparingly (~10%) as the corner accent bar on the banner block (or as the block fill on special templates like `Live Demo`), never dominating the workflow.
   - **Never use legacy pre-2026 colors:** Do not use legacy dark blue (`#00263E` / `0, 38, 62`), legacy gold (`#AA9767` / `170, 151, 103`), or legacy teal container colors (`#314c4a` / `#ecf2f2`).

2. **Monochrome `alteryx` Wordmark & Clear Space:**
   - Render the lowercase `alteryx` wordmark **monochrome in `Snow` (`#FFFFFF`) on `Slate` or `Slate` (`#1E1E1E`) on `Dove`/`Snow` ONLY**.
   - Preserve at least **1× the height of the letter `"x"`** as clear space on all sides of the wordmark (in the `1920×96` banner, the wordmark is `40px` tall at `x=40, y=28`, where `"x"` is `22.5px` tall and top/bottom clear space is `28px`).

3. **Brand Shapes & Line Library (No Particle Waves):**
   - Alteryx Brand Guidelines explicitly prohibit *"particle waves"*.
   - Use foundational geometric shapes (semicircle, forward-pointing chevrons/triangles), a uniform 8px dot-grid matrix, and a crisp `>= 1.5pt` horizontal forward arrow (never downward-facing), keeping illustrations separated from text.

4. **Typography (`Inter` with `Arial` Fallback):**
   - Default to **`Inter`** (`Inter` Bold for Banner category, Node 2 Title, and Container headers; `Inter` Regular for Node 3 Description).
   - Use **`Arial`** only when requested (`--font Arial`) for environments without `Inter` installed. Never use `Segoe UI` or `Helvetica`.

5. **8px Modular System & 12-Column (`1200px`) Grid:**
   - Align canvas coordinates, dimensions, and container gutters to multiples of **8px**:
     - Left margin: `x="56"` (`7 × 8px`), total layout width: `width="1200"` (`150 × 8px` = `12 × 100px`).
     - Node 1 (Banner): `x="56" y="56" width="1200" height="60"` (exact `20:1` aspect ratio matching the `1920×96` `BG_Image`).
     - Node 2 (Title): `x="56" y="128" width="1200" height="40"`.
     - Node 3 (Description): `x="56" y="176" width="1200" height="24"`.
     - Stage `ToolContainer`s: `y="216" height="376"`, separated by `24px` (`2` grid spaces on Designer's `12px` grid / `3 × 8px`) gutters so containers never overlap, with `Margin="24"`.

6. **CODE Tone of Voice (`Conversational, Open, Direct, Engaging`):**
   - When writing custom `Title`, `Description`, or `ToolContainer` captions for a user's template, write clear, direct, human-centric copy with no filler.

7. **Comment `TextBox` & Container-Alignment Spacer Rules:**
   - Always set `<Shape shape="3" />` (**None**) on every `TextBox` comment that contains text (`Title`, `Description`, or any custom note).
   - When using empty `TextBox` spacers solely to align or pre-size `ToolContainer`s, always set `<Shape shape="3" />` (**None**) and enter a **single whitespace character** (`<Text><![CDATA[ ]]></Text>`) as the value to avoid issues with empty comment text in Alteryx Designer.

---

## Installing Templates in Alteryx Designer Desktop

To make `.yxtd` templates available in Alteryx Designer Desktop under **File > New From Template…**:
- **User templates directory:** `%APPDATA%\Alteryx\Templates\` (or configure a shared template folder in **Options > User Settings > Edit User Settings > Defaults**).
