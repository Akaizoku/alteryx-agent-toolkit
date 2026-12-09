---
name: alteryx-workflow-builder
description: >-
  Build, format, refactor, and validate standalone, production-ready Alteryx
  Designer Desktop workflows (.yxmd). Use when creating or cleaning up any
  .yxmd workflow with Alteryx Brand Guidelines canvas styling, a 1200px header
  banner/title/subtitle stack, uniform top- and bottom-aligned stage
  ToolContainers, 12px-grid tool spacing, forward-flowing wire hygiene,
  built-in Message exception warnings, formatted Excel range overwrites,
  complete MetaInfo, relative path portability, and automated XML +
  AlteryxEngineCmd.exe verification.
---

# Alteryx Workflow Builder Skill

Build, format, refactor, and validate standalone, production-ready **Alteryx Designer Desktop workflows (`.yxmd`)** for any business use case — following official Alteryx Brand Guidelines, strict `12px`-grid canvas geometry, native-first XML hygiene, relative path portability, and automated pre-delivery verification.

> [!NOTE]
> This skill focuses on building clean, standalone `.yxmd` workflows (without demo-suite wrappers such as `overview.html`, `summary.html`, PDF one-pagers, or presenter scripts). To build a full executive demonstration suite around two workflows, use **`alteryx-demo-builder`** (which layers demo-specific assets on top of this skill).

## Required Companion Skills

Load and apply these companion skills alongside `alteryx-workflow-builder`:

- **`/alteryx-brand-guidelines`** *(bundled)* — Official Alteryx Brand Guidelines (`Snow #FFFFFF`, `Dove #F0F0F0`, `Slate #1E1E1E`, `Ocean #006FE5`, `45° Sunrise` gradient, `Inter` typography, and CODE tone of voice).
- **`/alteryx-workflow-template`** *(bundled)* — Generate the `1920×96` header banner (`BG_Image`) and base `.yxtd` stage container scaffold (`New-AlteryxWorkflowTemplate.ps1` / `generate_template.py`).
- **`/alteryx-designer`** — Inspect local Designer sample XML (`Find-DesignerSampleWorkflows.ps1`), author native tools, and execute/validate workflows via `Invoke-AlteryxWorkflow.ps1 -Json` or `AlteryxEngineCmd.exe`.

## Reference Map

| If the task involves… | Read / Use |
| :--- | :--- |
| Exact `.yxmd` header coordinates (`1200px` stack), uniform stage `ToolContainer` alignment (`12×12` whitespace spacers, 1-grid-space / `12px` container gap), non-truncating comments, tool spacing (`5` / `9` grid spaces), wire hygiene (`Wireless="True"`), `Message` exception warnings, `<MetaInfo>`, and formatted Excel range overwrite | [references/canvas-and-xml-standards.md](./references/canvas-and-xml-standards.md) |
| Automated static audit of `.yxmd` XML, brand colors, `<MetaInfo>`, `<Shape shape="3" />`, container gaps, GDI+ comment truncation, tool spacing, backward wires, and relative path portability | [scripts/Test-Workflow.ps1](./scripts/Test-Workflow.ps1) |

---

## Core Design Guardrails

Apply these rules to every `.yxmd` workflow you create or refactor:

1. **Native-First & AMP/E2 Engine:**
   - Build with **native Alteryx Designer tools** (verify XML structures against local Designer samples via `Find-DesignerSampleWorkflows.ps1` from `/alteryx-designer`).
   - Do not use ad-hoc Python, R, or Run Command tools unless explicitly requested by the user.
   - Enable the AMP/E2 engine (`RunE2="T"`, `<RunWithE2 value="True" />`) and horizontal layout (`<LayoutType>Horizontal</LayoutType>`).
2. **Alteryx Brand Styling (Zero Legacy Colors):**
   - Neutral `Snow #FFFFFF` canvas, `Dove #F0F0F0` stage `ToolContainer` fill with `Slate #1E1E1E` border/caption, `Inter` typography (`24pt Bold` Title, `9.75pt Regular` Subtitle, `9pt Regular` stage comments).
   - **Never** use legacy pre-2026 colors (`#00263E`, `#AA9767`, `#314C4A`, `#ECF2F2`).
3. **100% Relative Path Portability:**
   - Use relative `<File>` paths (e.g., `.\data\input\...`, `.\data\output\...`) unless the user explicitly specifies an external UNC/network or database connection. Never hardcode local machine paths such as `C:\Users\...`.
4. **Functional, Outcome-Oriented Documentation:**
   - Write concise business-outcome annotations on every tool and stage comment (e.g., *"Standardize invoice dates and currency codes"* rather than *"Formula tool"*).
   - Name every incoming connection on multi-input tools (`Union`, etc.) with a clear business stream name — never leave default `#1`, `#2`, `#3`.

---

## End-to-End Build Procedure

Execute these 5 phases in order when building or refactoring a standalone `.yxmd` workflow:

### Phase 1: Scope & Branded Header Scaffold

1. Confirm the workflow's business objective, input sources, core transformations/controls, and target outputs (use `/alteryx-asset-discovery` first if working with governed Alteryx One assets).
2. Generate the branded `1920×96` header banner (`BG_Image`) via `New-AlteryxWorkflowTemplate.ps1` (from `/alteryx-workflow-template`) using `-Theme "light"` (`Dove #F0F0F0` banner, `Slate #1E1E1E` monochrome `alteryx` wordmark), `-Accent "ocean"`, `-ContainerBorder "slate"`, and `-Font "Inter"` (pass `-Theme "dark"`, `-Tagline`, or `-ClientLogoPath` only if requested by the user).
3. Build the exact `1200px` top-down header stack (aligned at `x="56"`):
   - **`ToolID 1` Banner (`TextBox` with `BG_Image`):** `x="56" y="56" width="1200" height="60"`, `<Shape shape="3" />`
   - **`ToolID 2` Title (`TextBox`):** `x="56" y="128" width="1200" height="40"`, `Inter 24pt Bold`, `Slate #1E1E1E`, `<Shape shape="3" />`
   - **`ToolID 3` Subtitle (`TextBox`):** `x="56" y="176" width="1200" height="28"`, `Inter 9.75pt Regular`, `Slate #1E1E1E`, `<Shape shape="3" />`

### Phase 2: Stage `ToolContainer` Architecture

Read [references/canvas-and-xml-standards.md](./references/canvas-and-xml-standards.md) Sections 2–3 before authoring XML.

1. Organize the workflow into logical left-to-right stage `ToolContainer`s (typically 3–5 stages, e.g., **Data input**, **Data preparation**, **Data transformation**, **Data formatting**, **Data output**) starting directly beneath the Subtitle at the **exact same top `y` coordinate (`y="216"`)** and identical height.
2. Enforce **minimum 1-grid-space (`12px`) clear gap** between adjacent container outer borders — both declared XML `<Position>` bounds **and** `<ChildNodes>` + `Margin="24"` effective bounds — so containers never touch or overlap.
3. Set `<Shape shape="3" />` (None / borderless) on **every** `TextBox` comment in the workflow (banner, title, subtitle, stage comments, and spacers).
4. Place a non-truncating stage comment `TextBox` at the top of each stage container (`y="264"`, `width >= 200`, calculated height via `Inter 9pt Regular` metrics, `>= 20px` vertical clearance above the first row of tools).
5. Pin uniform top and bottom container edges using **`12×12` (1×1 grid space) whitespace spacer `TextBox`es** (`<Shape shape="3" />`, `<Text><![CDATA[ ]]></Text>` — single space, never empty) at the same top `y` (if not already anchored by the stage comment) and same bottom `y` (`maxToolY + 100`) inside every stage container.

### Phase 3: Tool Layout, Wire Hygiene & Outputs

Read [references/canvas-and-xml-standards.md](./references/canvas-and-xml-standards.md) Sections 4–7.

1. Snap tool coordinates to Alteryx's `12px` grid and enforce:
   - **Standard tools:** minimum **5 grid spaces (`60px` clear gap / `>= 120px` pitch)** horizontally and vertically (`120–132px` vertical pitch).
   - **Interface tools (`Questions.*`, `Action`, `Condition`, `ErrorMessage`):** minimum **9 grid spaces (`108px` clear gap / `>= 168px` pitch)**.
2. Keep all visible wires flowing strictly **left-to-right (`destination.x >= origin.x`)**. Set **`Wireless="True"`** whenever a connection must go backward or for long cross-stage reference feeds (lookup tables, configuration streams, secondary reporting taps).
3. Add concise business annotations to every tool and explicitly name every incoming connection on multi-input tools (`Union`, etc.).
4. Place a native `AlteryxBasePluginsGui.Message.Message` tool (`Type="Warning"`, `Priority="High"`) on every exception, validation failure, or unmatched stream so runs surface structured warnings in the Results log.
5. When writing into a formatted Excel workbook template, configure `DbFileOutput` with `FileFormat="25"`, `OutputOption="Overwrite"`, `PreserveFormat="True"`, `SkipFieldNames="True"`, and an explicit cell range.
6. Populate `<MetaInfo>` completely (`<NameIsFileName value="False" />`, `Name`, `Description`, `CategoryName`, `SearchTags`, `Author`, `Company`, `Copyright`).

### Phase 4: Static XML & Layout Audit

Run [scripts/Test-Workflow.ps1](./scripts/Test-Workflow.ps1) against the `.yxmd` file (or folder):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<skill-dir>/scripts/Test-Workflow.ps1" -Path ".\My Workflow.yxmd"
```

Resolve every failure (legacy colors, `<MetaInfo>`, `<Shape shape="3" />`, container alignment/gaps, GDI+ comment truncation, tool spacing, backward wires, AMP/E2 settings, and relative path portability) before executing.

### Phase 5: Local Alteryx Engine Execution & Verification

1. Run the workflow via `Invoke-AlteryxWorkflow.ps1 -Json` (from `/alteryx-designer`) or `AlteryxEngineCmd.exe`.
2. Confirm **0 errors**, substantive record counts along primary paths, expected `Message` warnings on exception streams, and verified output files.
