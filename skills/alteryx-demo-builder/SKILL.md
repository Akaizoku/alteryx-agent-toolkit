---
name: alteryx-demo-builder
description: >-
  Build complete, executive-ready, 100% portable Alteryx demonstration suites
  from a customer briefing dossier (context.md), prompt-provided customer
  context, or a generic domain/use-case brief (with no customer name or logo).
  Use when creating, updating, or auditing a customer-branded or generic
  Alteryx demo repository with an Overview menu workflow (.yxmd +
  overview.html), 2 complementary native workflows in a .yxwg group,
  deterministic dummy datasets, formatted Excel executive/client packs,
  natively generated interactive HTML5 executive reports, single-page A4
  portrait PDF executive one-pagers, AI-ready CSVs for Auto Insights and Agent
  Studio, non-expert README documentation, and a live presenter script.
---

# Alteryx Demo Builder Skill

Build complete, executive-ready, 100% portable **Alteryx** demonstration suites from a customer briefing dossier (`context.md`), prompt-provided customer context, or a **generic domain/use-case brief** (omitting any customer name or logo), following the exact canonical directory layout, Alteryx Brand Guidelines styling, native-only workflow XML conventions, IE11-safe Explorer Box UI, interactive HTML5 reporting pipeline, and automated verification gates.

## Required Companion Skills

Load and apply these companion skills alongside `alteryx-demo-builder`:

- **`/alteryx-brand-guidelines`** *(bundled)* — Official Alteryx Brand Guidelines (neutral canvas, `Ocean` / `Orchid` / `Sunflower` / `Mint` tokens, `45° Sunrise` gradient, monochrome wordmark clear space, `Inter` typography, and CODE tone of voice).
- **`/alteryx-workflow-template`** *(bundled)* — Generate custom `.yxtd` workflow templates locally in `templates/` with pixel-accurate `BG_Image` and `TemplateImage` via `New-AlteryxWorkflowTemplate.ps1`.
- **`/alteryx-designer`** — Inspect local Designer sample XML (`Find-DesignerSampleWorkflows.ps1`), author native tools, and execute/validate workflows via `Invoke-AlteryxWorkflow.ps1 -Json`.

## Approved Custom `.yxi` Tools (Mandatory When Installed)

Before authoring any `.yxmd` workflow, scan `%APPDATA%\Alteryx\Tools` and `C:\ProgramData\Alteryx\Tools` to detect the latest installed versioned folder for each approved companion tool below. **Whenever a tool is installed locally, you MUST use it** instead of manual workarounds or static dummy tables:

| Capability | Approved Tool | Local Folder Prefix | When to Use |
| :--- | :--- | :--- | :--- |
| **Interactive HTML5 Reports** | [HTML Report](https://github.com/Akaizoku/alteryx-html-report) | `HTMLReport_*` | **Always** use in Custom HTML Template mode (`report_shell.html` + `{{JSON_DATA}}`) to generate every interactive HTML5 executive report (instead of the manual 6-tool `\0` pipeline). |
| **EUR Reference FX Rates** | [ECB Euro FX Reference Rates](https://github.com/Akaizoku/alteryx-ecb-fx-rates) | `ECB_Euro_FX_Reference_Rates_*` | **Always** use when a workflow requires exchange rates with **`EUR`** as the reference/base currency. |
| **GBP Reference FX Rates** | [BoE Spot Rates](https://github.com/Akaizoku/alteryx-boe-fx-rates) | `BoE_Spot_Rates_*` | **Always** use when a workflow requires exchange rates with **`GBP`** as the reference/base currency. |

If a required tool is **not** installed locally, inform the user with its GitHub Releases link above so they can install the `.yxi`; only fall back to the native `\0` HTML pipeline or a dummy FX table if the user opts not to install it (or when the base currency is neither `EUR` nor `GBP`). See [references/canvas-and-xml-standards.md](./references/canvas-and-xml-standards.md) Sections 8 and 9 for exact XML contracts.

## Reference Map

| If the task involves… | Read / Use |
| :--- | :--- |
| `.yxmd` canvas coordinates (`1200px` header stack, `y="557"` containers with minimum 2-grid-space / `24px` gap, minimum 5-grid-space / `60px` tool gap = `120px` pitch), native XML, `Message` warnings, `<MetaInfo>`, Excel range overwrite, or native HTML5 report pipeline | [references/canvas-and-xml-standards.md](./references/canvas-and-xml-standards.md) |
| `overview.html` (`1200×1092`), `summary.html` (`1200×336`), IE11/Trident layout & zoom lock, `alteryx-chrome:` protocol launcher, or interactive HTML5 report UX | [references/explorer-box-and-html-reports.md](./references/explorer-box-and-html-reports.md) |
| Single-page A4 portrait (`210mm × 297mm`) PDF one-pagers (`<Suite> Demo Overview - One Pager.pdf` + `<Use Case Title> - One Pager.pdf`), headless Chrome screenshots, inline `.yxmd` vector SVG rendering, and `794×1123` PNG visual verification | [references/one-pager-pdf-generation.md](./references/one-pager-pdf-generation.md) |
| Dummy data generation (`generate_demo_data.py`), `Reset-DemoEnvironment.ps1`, AI-ready CSVs, non-expert `README.md`, Mermaid diagrams, Glossary, or `demo.md` (Great Demo! presenter runbook) | [references/documentation-and-ai-deliverables.md](./references/documentation-and-ai-deliverables.md) |
| Pre-delivery automated verification gates (Brand/XML, Engine execution, Output integrity, Portability & Links) | [references/verification-checklist.md](./references/verification-checklist.md) |
| Building `OpenInChrome.exe`, registering `alteryx-chrome:`, shipping the optional manual `Setup-DemoEnvironment.ps1` / `Set-DemoJunction.ps1` (`C:\demo` junction + `attrib +S C:\demo /L` + `SHELL32.dll,207` icon + Quick Access pin), or auditing a finished demo suite | [scripts/Build-OpenInChrome.ps1](./scripts/Build-OpenInChrome.ps1), [scripts/Register-AlteryxChromeProtocol.ps1](./scripts/Register-AlteryxChromeProtocol.ps1), [scripts/Set-DemoJunction.ps1](./scripts/Set-DemoJunction.ps1), [scripts/Setup-DemoEnvironment.ps1](./scripts/Setup-DemoEnvironment.ps1), [scripts/Test-DemoSuite.ps1](./scripts/Test-DemoSuite.ps1) |

---

## Core Scoping & Messaging Rules

Apply these rules across every UI header, HTML brief, workflow annotation, README, and presenter script:

1. **Right-Sized Complexity (First Demo / PoC):**
   - Propose **2 complementary use-cases** showcasing distinct Alteryx strengths (e.g., *Use Case A*: multi-system cleansing, mapping, FX conversion, and formatted Excel range overwrite; *Use Case B*: unstructured text parsing, 3-way reconciliation, tolerance/aging rules, and exception routing).
   - Keep each workflow concise (**~12–18 core business tools**, excluding lightweight HTML-report packaging) so it walks through live in 10–15 minutes.
2. **Platform & Governance Framing (No "End-User Compute" / "EUC"):**
   - Refer to **Alteryx** and the **Alteryx One platform** as a unified, governed enterprise solution rather than repeatedly saying *"Alteryx Designer"* in customer-facing overview copy.
   - **Never** mention **"end user compute"**, **"end-user compute"**, **"end-user computing"**, or **"EUC"** in any generated asset (overview/summary HTML, interactive HTML5 reports, PDF one-pagers, workflow annotations, READMEs, or presenter scripts).
   - Emphasize the **governance** aspect of the Alteryx solution through the **Alteryx One platform** with **automation and controls** — bringing **both flexibility** through the **Designer business-friendly interface** and a **secure, governed production platform**.
3. **Optional Customer Reference (Customer-Branded vs. Generic Demos):**
   - **Customer-Branded Mode (customer specified):** Use the client's clean brand name (e.g., `Acme Financial`), omitting regional/legal branch suffixes (e.g., `Europe S.à r.l.`) in UI headers and overview copy unless specifically required, and co-brand headers/banners with the client emblem.
   - **Generic / Domain Mode (no customer specified):** Omit all customer names and logos across every asset (banners, `overview.html`, HTML5 reports, PDF one-pagers, READMEs, and `demo.md`). Never invent a placeholder company name or fake client logo unless explicitly asked — use pure Alteryx branding (`alteryx` wordmark only, or `alteryx | <Domain>` where helpful) and name suite-level files after the target domain or use-case area (e.g., `Finance Demo.yxwg`, `Finance Demo Overview.yxmd`).
4. **Evergreen Briefing Cards:** Never hardcode session dates in the Overview hero card so the demo stays reusable.
5. **Audience-Facing Copy Only:** Never include internal presenter labels (such as `"Platform Positioning:"`) or menu instructions (such as `"Click any card to open…"`). Convey business value directly.
6. **Functional, Not Technical:** Describe **business outcomes** (e.g., *"reconciles investor capital calls against custodian bank statements"*), never tool mechanics (`RegEx`, `3-Way Join`, `L/J/R`, `CSV`) in cards, badges, or executive briefs.
7. **No Arbitrary Numbers:** Never display `"Use Case 1"` / `"Use Case 2"` labels in the Overview menu or individual workflow HTML briefs unless the workflows form a strict sequential pipeline.
8. **CODE Tone of Voice:** Keep all copy Conversational, Open, Direct, and Engaging per `/alteryx-brand-guidelines`.

---

## Canonical Repository Structure & Naming

### Naming Conventions

- Use **Title Case with spaces** (no underscores, no leading `00_`/`01_` prefixes) for all audience-facing `.yxmd` filenames, `.yxwg` workflow groups, and use-case folders.
- Include numeric prefixes **only** when workflows execute as a mandatory sequential pipeline.
- Define **`<Suite>`** as the simplified `<Client>` name for customer-branded demos (e.g., `Acme Financial`) or the target `<Domain>` / use-case area for generic demos (e.g., `Finance`, `Supply Chain`, `Tax Compliance`).
- Name the homepage workflow **`<Suite> Demo Overview.yxmd`** (backed by `overview.html`) and the workflow group **`<Suite> Demo.yxwg`**.

### Required Directory Layout

```text
./
├── README.md                                          # Non-expert repo overview, Mermaid flows & glossary
├── context.md                                         # Source customer or domain/use-case brief (provided or synthesized)
├── demo.md                                            # Configuration & Great Demo! live presenter script (TOC + 2 parts)
├── <Suite> Demo.yxwg                                  # Workflow group opening all workflows (Overview first)
├── <Suite> Demo Overview.yxmd                         # Starting-point executive menu workflow
├── <Suite> Demo Overview - One Pager.pdf              # Branded single-page A4 suite overview executive PDF
├── overview.html                                      # Branded homepage rendered inside Overview workflow
├── assets/
│   ├── alteryx-wordmark-snow.png                      # Pre-rendered 1:1 (101x30) monochrome Snow logo
│   ├── <client>-icon.svg                              # (Optional — customer-branded only) Monochrome/white client emblem SVG
│   └── <client>-icon.png                              # (Optional — customer-branded only) Transparent PNG emblem (>=80px tall)
├── templates/
│   └── <Domain_Template>.yxtd                         # Local custom Light-Theme workflow templates
├── scripts/
│   ├── generate_demo_data.py                          # Deterministic dummy dataset & Excel template generator
│   ├── Reset-DemoEnvironment.ps1                      # One-click pre-demo reset script
│   ├── Setup-DemoEnvironment.ps1                      # Optional manual setup (alteryx-chrome: + C:\demo junction, icon & Quick Access)
│   ├── Set-DemoJunction.ps1                           # Optional C:\demo NTFS junction (+S via /L), SHELL32.dll,207 icon & Quick Access pin
│   ├── OpenInChrome.exe                               # Zero-flash WindowsApplication external launcher
│   ├── Register-AlteryxChromeProtocol.ps1             # Per-user HKCU protocol registration/uninstall
│   └── EXPLORER_BOX_CHROME_LAUNCHER.md                # Reusable technical guide for external links
└── <Use Case Title>/
    ├── <Use Case Title>.yxmd                          # Branded runnable workflow
    ├── <Use Case Title> - One Pager.pdf               # Branded single-page A4 portrait executive PDF
    ├── README.md                                      # Detailed use-case guide & AI starter prompts
    ├── summary.html                                   # Embedded 1200px canvas executive brief
    └── data/
        ├── input/                                     # Messy dummy source files (.xlsx / .csv)
        ├── template/                                  # Pristine Excel backup + HTML5 report shell
        └── output/
            ├── <Executive_Pack>.xlsx                  # Populated formatted Excel deliverable (or <Client_Pack>.xlsx)
            ├── <Control_and_Exception_Logs>.xlsx      # Audit & exception outputs
            ├── <Interactive_Report>.html              # Natively generated interactive HTML5 dashboard
            └── auto_insights/
                └── <Dataset>_AI_Ready.csv             # Flat multi-period dataset for Auto Insights & Agent Studio
```

### 100% Relative Path Portability Rules

Every reference must work untouched if the repository is moved to any path, drive, or NTFS directory junction (e.g., `C:\demo`):

- **`.yxmd` workflows:** Relative `<File>` paths (`.\data\input\...`, `.\data\output\...`) and `<URL>` paths (`.\overview.html`, `.\summary.html`).
- **`.yxwg` workflow group:** Relative `<document file=".\..." />` paths in presentation order (`<Suite> Demo Overview.yxmd` first).
- **Python scripts:** `ROOT = Path(__file__).resolve().parent.parent`.
- **PowerShell scripts:** `$root = Split-Path -Parent $PSScriptRoot` and `$exePath = Join-Path $PSScriptRoot "OpenInChrome.exe"`.
- **HTML links (`overview.html` & `summary.html`):** Store relative paths in `data-rel="..."` (with relative `href` fallback) and resolve dynamically at runtime from `window.location.href` into `alteryx-chrome:<canonical-windows-path>`.

---

## End-to-End Build Procedure

Execute these 9 phases in order when building a new demo suite from `context.md` or prompt-provided customer or domain/use-case context:

### Phase 1: Scope & Brand Template Setup

1. Gather context from `context.md` if present, **or directly from the user's prompt** (and any attached/referenced notes). Customer references are **optional**:
   - If a customer is specified, build a **customer-branded demo** (`<Suite>` = simplified client name).
   - If no customer is specified (e.g., a generic industry, department, or use-case showcase), build a **generic demo** (`<Suite>` = target domain/area) with **no customer name or logo** — do **not** ask for a customer name.
   - When context is provided in the prompt without a pre-existing `context.md`, synthesize a clean `context.md` at the repository root so the demo stays self-contained and reproducible (only ask brief clarifying questions if critical details like target industry/domain or pain points are missing). From that context, define **2 complementary use-cases** (each ~12–18 core business tools) with clean Title Case folder/workflow names.
2. Prepare brand assets first (and customer logo assets **only for customer-branded demos**):
   - `assets/alteryx-wordmark-snow.png` (always required — pre-rendered at exact `101×30 px` using `.NET` `HighQualityBicubic` resampling)
   - *Customer-branded demos only:* `assets/<client>-icon.svg` (clean monochrome/white client emblem SVG for `overview.html`, HTML5 reports, and PDF one-pagers) and `assets/<client>-icon.png` (transparent raster PNG of the customer logo/emblem at `>= 80px` height for embedding in `.yxmd` workflow banners). For generic demos, omit both files.
3. Generate one custom `.yxtd` template per use-case in `templates/` using `New-AlteryxWorkflowTemplate.ps1` from `/alteryx-workflow-template`:
   - `-Theme "light"` (`Dove #F0F0F0` banner, `Slate #1E1E1E` monochrome `alteryx` wordmark)
   - `-Name "<Use-Case Domain>"` (e.g., `"Fund Accounting"`, `"Fund Control"`) in `Ocean #006FE5` with `Snow #FFFFFF` text and the `45° Sunrise` (`#FFC500` → `#F569FF`) corner accent bar
   - *Customer-branded demos:* pass `-ClientLogoPath "./assets/<client>-icon.png"` (plus `-TintClientLogo` when using a monochrome emblem so it renders in `Slate #1E1E1E` on the light `Dove` banner) and `-Tagline "<Client Name>"` so every use-case workflow banner renders the same co-branded `alteryx | [Client Emblem] Client Name` lockup as `overview.html`
   - *Generic demos:* omit `-ClientLogoPath` and `-TintClientLogo` (and either omit `-Tagline` for a pure `alteryx` banner or pass `-Tagline "<Domain>"` for a domain text lockup — never a customer name or logo)
   - `-Accent "ocean"`, `-ContainerBorder "slate"`, `-Font "Inter"`
4. Enforce strict Alteryx Brand palette guardrails: **never** use legacy pre-2026 colors (`#00263E`, `#AA9767`, `#314C4A`, `#ECF2F2`) or particle waves.

### Phase 2: Deterministic Dummy Data & Reset Tooling

Read [references/documentation-and-ai-deliverables.md](./references/documentation-and-ai-deliverables.md) for full dataset rules.

1. Author `scripts/generate_demo_data.py` (runnable via `uv run --with openpyxl`) to deterministically generate all messy input files in `<Use Case Title>/data/input/` and pristine formatted Excel client pack templates in `<Use Case Title>/data/template/` (and initial copies in `data/output/`).
2. Plant realistic anomalies (metadata headers, embedded subtotals, whitespace, signed single-column amounts, unmapped codes, unstructured remittance text, tolerance vs. material variances, overdue items, unidentified cash) across **multiple dates/periods** (e.g., 3 months or Q3 + Q4) so Auto Insights immediately detects time-series trends.
3. Author `scripts/Reset-DemoEnvironment.ps1` to restore pristine templates and clear generated outputs in 1 second before any live demo.

### Phase 3: Interactive HTML5 Report Shells

Read [references/explorer-box-and-html-reports.md](./references/explorer-box-and-html-reports.md) before authoring HTML shells.

1. Create `<Use Case Title>/data/template/report_shell.html` for each use-case, 100% offline-safe (zero external CDN links), using the **`{{JSON_DATA}}`** placeholder token (and optional metadata tokens `{{REPORT_TITLE}}`, `{{GENERATED_AT}}`, `{{ROW_COUNT}}`, `{{COLUMN_COUNT}}`, `{{GROUP_VALUE}}`) populated by the **HTML Report** (`alteryx-html-report`) tool in Custom HTML Template mode (compute KPIs, charts, and table aggregations client-side in JS from `{{JSON_DATA}}` so a single `HTMLReport` node replaces the multi-tool JSON pipeline).
2. Apply all mandatory visual/UX standards: standardized Slate `#1E1E1E` + `5px 45° Sunrise` + `4px Ocean #006FE5` header with embedded base64 monochrome Snow wordmark (plus inline client SVG and simplified client name when customer-branded; pure Alteryx wordmark when generic), single report-wide currency badge (`All figures in <CCY>`), 4px left accent bars on every KPI card (`Ocean`, `Slate`, `Sunflower`, `Mint`), amber/red audit exception badges (never magenta/purple), symmetrical `1fr 1fr` charts with identical `.bar-row` grid columns and inline legends, and interactive tables with click-to-sort headers plus drag-to-resize `.col-resizer` handles.

### Phase 4: Build Alteryx Workflows (`.yxmd`) & Group (`.yxwg`)

Read [references/canvas-and-xml-standards.md](./references/canvas-and-xml-standards.md) before authoring XML.

1. Run the preflight local tool check (`%APPDATA%\Alteryx\Tools` and `C:\ProgramData\Alteryx\Tools`) to resolve the installed versioned folder names for `HTMLReport_*`, `ECB_Euro_FX_Reference_Rates_*`, and `BoE_Spot_Rates_*`. Build each use-case `.yxmd` using **native Alteryx Designer tools** (verified against local samples via `Find-DesignerSampleWorkflows.ps1`) plus the **approved custom `.yxi` tools** above whenever installed (`HTMLReport` for interactive HTML5 reports; `ECB Euro FX Reference Rates` for `EUR`-base FX; `BoE Spot Rates` for `GBP`-base FX), with AMP/E2 enabled (`RunE2="T"`, `<RunWithE2 value="True" />`) and `<LayoutType>Horizontal</LayoutType>`.
2. Implement the exact `1200px` top-down header stack (`x="54"` — including the banner `BG_Image` matching `overview.html`: co-branded `alteryx | [Client Emblem] Client Name` for customer-branded demos, or pure `alteryx` / `alteryx | <Domain>` for generic demos), standalone `HtmlBox` (`x="54" y="210" width="1200" height="336"`, `.\summary.html`), and 5 uniform top- and bottom-aligned stage `ToolContainer`s (`y="557"`) separated by a minimum of **2 grid spaces (`24px` on Alteryx's `12px` grid)** between container outer borders (including after `Margin="24"` expansion around `<ChildNodes>`) so containers never overlap, with `<Shape shape="3" />` (None) on **all** `TextBox` comments, non-truncating stage comments (`y="606"`, `width >= 200px`, calculated height, `>= 20px` clearance above tools), and **`12×12` (1×1 grid space) whitespace spacer comments** (`<Shape shape="3" />`, `width="12" height="12"`, `<Text><![CDATA[ ]]></Text>`) pinning every container to the exact same top and bottom positions while remaining selectable and movable.
3. Enforce a minimum **5 grid spaces (`60px`, the width of one tool) of empty gap between standard tools** (`>= 120px` / 10-grid-space horizontal pitch, `120–132px` vertical pitch) and **9 grid spaces (`108px`) of empty gap between Interface tools** (`>= 168px` / 14-grid-space pitch) on Alteryx's `12px` grid so icons and annotations never overlap, concise business annotations on every tool, explicitly named multi-input connections (never `#1`/`#2`), **zero backward visible wires** (keep wired flow left-to-right; set `Wireless="True"` whenever a connection must go backward or for long cross-stage reference feeds), native `Message` warnings (`Type="Warning"`, `Priority="High"`) on every exception stream, and populated `<MetaInfo>` (`NameIsFileName="False"`).
4. Produce all **4 synchronized outputs per workflow**:
   - Formatted Excel client pack (`FileFormat="25"`, `OutputOption="Overwrite"`, `PreserveFormat="True"`, `SkipFieldNames="True"`, explicit cell range) + Control/Exception logs workbook
   - Interactive HTML5 executive report generated via the **HTML Report** (`HTMLReport_*`) tool in Custom HTML Template mode (`.\data\template\report_shell.html` → `.\data\output\<Interactive_Report>.html`; fall back to the native `\0`-delimited pipeline only if `HTMLReport` is not installed)
   - Flat multi-period AI-ready CSV in `data/output/auto_insights/`
   - Embedded `summary.html` brief
5. Build `<Suite> Demo Overview.yxmd` (embedding `.\overview.html` in a `1200×1092` `HtmlBox` with populated `<MetaInfo>`) and `<Suite> Demo.yxwg` listing relative paths with Overview first.

### Phase 5: Explorer Box UI (`overview.html`, `summary.html`) & External Launcher

Read [references/explorer-box-and-html-reports.md](./references/explorer-box-and-html-reports.md).

1. Author `overview.html` (`1200×1092`, zero scrollbars) and each `<Use Case Title>/summary.html` (`1200×336`, `body { padding: 0; width: 1200px; }`, zero scrollbars) using IE11/Trident-safe CSS (`X-UA-Compatible`, `display: table` / `display: table-cell`) and the `fitToBox()` proportional zoom lock.
2. Build `scripts/OpenInChrome.exe` using [scripts/Build-OpenInChrome.ps1](./scripts/Build-OpenInChrome.ps1) (zero-flash C# `WindowsApplication` launching `.xlsx`/`.yxmd` via Windows Shell and `.html`/folders in **Google Chrome** with `--disable-features=AutofillAiWalletPrivatePasses` — never `msedge`).
3. Copy [scripts/Register-AlteryxChromeProtocol.ps1](./scripts/Register-AlteryxChromeProtocol.ps1), [scripts/Set-DemoJunction.ps1](./scripts/Set-DemoJunction.ps1), and [scripts/Setup-DemoEnvironment.ps1](./scripts/Setup-DemoEnvironment.ps1) into `<demo-repo>/scripts/`, and write `scripts/EXPLORER_BOX_CHROME_LAUNCHER.md`.
4. **Keep `C:\demo` junction creation optional and user-driven:** Do **not** automatically create `C:\demo` during demo generation. Instead, ship `scripts/Setup-DemoEnvironment.ps1` (which calls `Register-AlteryxChromeProtocol.ps1` and `Set-DemoJunction.ps1`) so users can run it manually if they want to register `alteryx-chrome:`, create/update the `C:\demo` NTFS directory junction, run `attrib +S C:\demo /L` immediately after creating the junction (so `+S` applies to the junction link itself rather than the target folder), apply the `%SystemRoot%\System32\SHELL32.dll,207` custom folder icon via `desktop.ini`, and pin `C:\demo` to File Explorer Quick Access:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Setup-DemoEnvironment.ps1
```

### Phase 6: Execute Workflows & Verify Live Outputs

1. Run every use-case workflow via `Invoke-AlteryxWorkflow.ps1 -Json` (from `/alteryx-designer`).
2. Confirm **0 errors**, substantive record counts, and exact expected `Message` tool warnings on every exception stream.
3. Verify Excel outputs preserve formulas and styling, HTML5 reports contain zero `{{...}}` placeholders and parseable JSON matching Excel totals, and AI-ready CSVs have clean headers, ISO `YYYY-MM-DD` dates, and balanced totals.

### Phase 7: Generate Executive A4 PDF One-Pagers (Suite Overview + Per-Use-Case)

Read [references/one-pager-pdf-generation.md](./references/one-pager-pdf-generation.md) before generating one-pagers.

1. Capture live screenshots (`1360×860`) of each use-case's generated interactive HTML5 report via synchronous headless `chrome.exe` (`--headless=new --disable-gpu --disable-features=AutofillAiWalletPrivatePasses --user-data-dir=<temp_profile>`).
2. **Per-Use-Case One-Pagers (`<Use Case Title>\<Use Case Title> - One Pager.pdf`):** Parse each use-case's `.yxmd` XML directly (`GuiSettings`, `Properties/Annotation`, `Connections`, `ToolContainer`) to render a crisp inline vector `<svg>` workflow diagram, and assemble a self-contained A4 portrait (`210mm × 297mm`) HTML page (`2.2mm` `45° Sunrise` strip, `Slate` Hero Header, 4-Card Impact KPI Strip, Section 01 Executive Overview, Section 02 Workflow SVG + AMP runtime badge, Section 03 Live Output Screenshot + Deliverables bar, pinned `Slate` Footer).
3. **Suite Overview One-Pager (`<Suite> Demo Overview - One Pager.pdf` at repo root):** Assemble a matching single-page A4 portrait (`210mm × 297mm`) executive summary covering the full demonstration suite: `2.2mm` `45° Sunrise` strip, `Slate` Hero Header with `Demo Suite Overview` pill, 4-Card Suite KPI Strip (module count, total controls/exceptions, synchronized deliverables, combined AMP runtime), Section 01 Executive Overview & Value Summary, Section 02 End-to-End Suite Breakdown (equal-width workflow cards with domain pill, per-workflow runtime, 3 functional bullets, verified `Live Result:` box, and unified narrative + combined AMP runtime badge), Section 03 Executive Outputs & Governance in Action (side-by-side live HTML5 report screenshots with verified KPI captions, Synchronized Suite Deliverables bar, and 3 platform value pillars: *Business-Friendly Interface*, *Platform-Wide Governance*, *AI-Ready Intelligence*), and pinned `Slate` Footer.
4. Print every one-pager to PDF via headless Chrome (`--no-pdf-header-footer --print-to-pdf=...`), assert `pages == 1` on each PDF, render a `794×1123` PNG preview for each, and visually inspect to confirm zero overflow/clipping (iterating vertical spacing if needed).

### Phase 8: Documentation & Presenter Script

Read [references/documentation-and-ai-deliverables.md](./references/documentation-and-ai-deliverables.md).

1. Write the non-expert root `README.md` with plain-English use-case explanations, Mermaid `flowchart LR` diagrams (quoted labels, no HTML tags), inline first-use definitions + alphabetical domain-only Glossary (never defining Alteryx product names), and an expanded Repository Structure tree with `#` comments aligned 2 spaces past the longest path.
2. Write each `<Use Case Title>/README.md` with business narrative, inputs/outputs, and AI starter prompts.
3. Write `demo.md` with a **Table of Contents** and two distinct sections: **Part 1 — Configuration & Pre-Demo Setup** (environment reset checklist, exact CSV paths, Date/Segment mappings, Measure Polarity tables, Preset Report setup table, and Agent Studio instructions) and **Part 2 — Live Demo Script** following the **Great Demo! methodology** (starting in Agent Studio with 5 persona-mapped live prompts and **verified expected answers computed from the live CSV outputs**, then peeling back the layers to Auto Insights, executive HTML5/Excel outputs via `<Suite> Demo Overview.yxmd`, and finally the underlying `.yxmd` workflows).

### Phase 9: Final Automated Verification

Read [references/verification-checklist.md](./references/verification-checklist.md) and run [scripts/Test-DemoSuite.ps1](./scripts/Test-DemoSuite.ps1) against the generated demo root. Do not deliver until all 4 audit gates pass with zero failures, including a clean `Reset-DemoEnvironment.ps1` + re-run repeatability check.
