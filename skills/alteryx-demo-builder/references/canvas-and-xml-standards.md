# Alteryx Workflow Canvas & XML Design Standards

Strict rules for authoring `.yxmd` workflows and `.yxwg` workflow groups in Alteryx Executive Demo suites.

## 1. Native Tools, Approved Custom `.yxi` Tools & Engine Settings

- Build with **native Alteryx Designer tools** (verified against local installed samples using `Find-DesignerSampleWorkflows.ps1` from `/alteryx-designer`) plus the **approved companion `.yxi` tools** below whenever they are installed locally:
  - **Interactive HTML5 Reports:** [HTML Report](https://github.com/Akaizoku/alteryx-html-report) (`HTMLReport_*`)
  - **EUR Reference FX Rates:** [ECB Euro FX Reference Rates](https://github.com/Akaizoku/alteryx-ecb-fx-rates) (`ECB_Euro_FX_Reference_Rates_*`)
  - **GBP Reference FX Rates:** [BoE Spot Rates](https://github.com/Akaizoku/alteryx-boe-fx-rates) (`BoE_Spot_Rates_*`)
- Detect the exact installed versioned folder names before authoring XML (never hardcode a version suffix without checking):

```powershell
$toolRoots = @("$env:APPDATA\Alteryx\Tools", "C:\ProgramData\Alteryx\Tools") | Where-Object { Test-Path $_ }
Get-ChildItem $toolRoots -Directory -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -match '^(HTMLReport|ECB_Euro_FX_Reference_Rates|BoE_Spot_Rates)_' } |
  Sort-Object Name -Descending | Select-Object Name, FullName
```

- Never use ad-hoc Python, R, or Run Command tools unless explicitly approved by the user.
- Enable the AMP/E2 engine and horizontal layout on every workflow:
  - Root attribute: `RunE2="T"`
  - Properties: `<RunWithE2 value="True" />`
  - Layout: `<LayoutType>Horizontal</LayoutType>`

## 2. Exact Top-Down `1200px` Header & Documentation Stack

Every use-case `.yxmd` workflow must use this exact vertical stack aligned at `x="54"` and `width="1200"`:

| Element | ToolID / Plugin | Exact Coordinates | Styling / Configuration |
| :--- | :--- | :--- | :--- |
| **Banner** | `ToolID 1` (`TextBox` with `BG_Image`) | `x="54" y="54" width="1200" height="60"` | Exact `20:1` aspect ratio; `<Shape shape="3" />` (None / borderless); matches `overview.html`: co-branded `alteryx \| [Client Emblem] Client Name` lockup (via `-ClientLogoPath` + `-Tagline` in `New-AlteryxWorkflowTemplate.ps1`) for customer-branded demos, or pure `alteryx` (optionally `alteryx \| <Domain>`, omitting `-ClientLogoPath` / `-TintClientLogo`) for generic demos |
| **Title** | `ToolID 2` (`TextBox`) | `x="54" y="126" width="1200" height="40"` | `Inter 24pt Bold`, `Slate #1E1E1E`, `<Shape shape="3" />` |
| **Subtitle** | `ToolID 3` (`TextBox`) | `x="54" y="174" width="1200" height="28"` | `Inter 9.75pt Regular`, `Slate #1E1E1E`, `<Shape shape="3" />` |
| **Standalone Embedded Brief** | `AlteryxGuiToolkit.HtmlBox.HtmlBox` | `x="54" y="210" width="1200" height="336"` | Placed directly below Subtitle with **no wrapping container**; `<URL>.\summary.html</URL>`; `<HideAddressBar value="True" />`; zero scrollbars at normal zoom |

### Overview Workflow (`<Suite> Demo Overview.yxmd`)

- Embeds `.\overview.html` inside a standalone `AlteryxGuiToolkit.HtmlBox.HtmlBox` sized `width="1200" height="1092"` with `<HideAddressBar value="True" />` so the entire executive menu renders with zero scrollbars.
- Includes populated `<MetaInfo>` with `<NameIsFileName value="False" />`.

## 3. Uniform Top & Bottom-Aligned Stage Containers (`y="557"`)

- Start all **5 stage `ToolContainer`s** directly beneath the Explorer Box at the **exact same top `y` coordinate (`y="557"`) and identical `height`** so all 5 containers form a uniform horizontal band with identical top and bottom edges.
- **Minimum 2-Grid-Space Container Spacing (`24px` Clear Gap, Zero Overlap) (Mandatory):** Leave at least **2 grid spaces (`24px` on Alteryx's `12px` grid)** of empty space between adjacent `ToolContainer` outer borders (both horizontally between consecutive stage containers and vertically between stacked containers) so containers never touch or overlap. Because Alteryx Designer dynamically computes each container's visual bounds from its `<ChildNodes>` plus `<Style Margin="24" />` (and its caption bar on top), ensure both the declared XML `<Position>` bounds (`nextX - (prevX + prevWidth) >= 24`, or `lowerY - (upperY + upperHeight) >= 24`) **and** the child-derived bounds (`minChildX_next - maxChildRight_prev >= marginPrev + 24 + marginNext`, i.e., `>= 72px` when `Margin="24"`) maintain at least a `24px` clear gap. Verified automatically by `scripts/Test-DemoSuite.ps1`.
- **Shape = None on All Comments (Mandatory):** Every `AlteryxGuiToolkit.TextBox.TextBox` in the workflow — banner, title, subtitle, stage comments, and blank spacers — **must** set `<Shape shape="3" />` (None / borderless).
- Place a functional comment `TextBox` at the **top** of every stage container at **`y="606"`** (`Inter 9pt Regular`, `<Shape shape="3" />`, `<Justification Justification="3" />`, `Slate #1E1E1E` text on `Dove #F0F0F0` fill) explaining the stage's business purpose.
- **Uniform Top & Bottom Container Sizing via `12×12` (1×1 Grid Space) Whitespace Spacer Comments (Mandatory):** Because Alteryx Designer dynamically resizes each `ToolContainer` around its `<ChildNodes>`, place a **`12×12` (1 grid space wide × 1 grid space tall on Alteryx's `12px` grid) whitespace spacer `TextBox`** (`width="12" height="12"`, `<Shape shape="3" />`, single-space whitespace content `<Text><![CDATA[ ]]></Text>`) inside every stage container at the **same top `y`** (if not already anchored at `y="606"` by the stage comment) and at the **same bottom `y`** (`y_bottom`, positioned below the lowest tool and its 2-line annotation across all 5 stages, e.g., `maxToolY + 100`) so Designer renders all 5 containers with **identical top and bottom positions**. Using a single whitespace (since Alteryx does not allow completely empty comment text), `<Shape shape="3" />` (no shape), and `12×12` dimensions keeps the spacer invisible while remaining large enough for users to select and move if needed:

```xml
<Node ToolID="901">
  <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
    <Position x="80" y="1100" width="12" height="12" />
  </GuiSettings>
  <Properties>
    <Configuration>
      <Text><![CDATA[ ]]></Text>
      <Font name="Inter" size="8.25" style="0" />
      <TextColor name="Black" />
      <FillColor r="240" g="240" b="240" />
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
```

- **Non-Truncating Comment `TextBox` Sizing (Mandatory):** Alteryx Designer clips `TextBox` text strictly at its XML `<Position width="..." height="..." />` bounds (it does not auto-grow). Never use narrow or fixed-height comment boxes that clip text — especially on single-column stages such as **Input** and **Output**:
  - **Minimum Width:** Set `width >= 200` on every stage comment `TextBox` (even for single-column Input/Output containers); for multi-column stages, span the inner width of the stage's tools (`max(200, (maxToolX + 60) - minToolX)`).
  - **Calculated Height (Zero Clipping):** Size `height` from the actual wrapped text at `Inter 9pt Regular` inside `width - 12px` using conservative GDI+ metrics (`charsPerLine = floor((width - 12) / 6.5)`, `height >= wrappedLines * 18 + 14`, minimum `44px`; or measure with `.NET System.Drawing.Graphics.MeasureString` and enforce `height >= ceil(measuredHeight * 1.15 + 8)`). Verified automatically by `scripts/Test-DemoSuite.ps1`.
  - **Concise Stage Copy:** Keep each stage comment to 1–2 concise sentences (~60–130 characters) so it reads cleanly in 2–3 lines.
  - **Vertical Clearance Above Tools:** Start the first row of workflow tools inside every stage container at least **`20px` below the bottom of the tallest stage comment `TextBox`** (`y_first_tool >= 606 + maxCommentHeight + 20`, snapped to the `12px` grid, e.g., `y="690"` or `y="702"`) so comments never collide with tool icons.
- Use Alteryx Brand Guidelines container styling (`Dove #F0F0F0` fill, `Slate #1E1E1E` border/caption).

## 4. Tool Spacing, Annotations & Wire Hygiene

- **Minimum 5-Grid-Space Tool Spacing (Standard Tools) & 9-Grid-Space Spacing (Interface Tools) (Mandatory):** On Alteryx Designer's default `12px` canvas grid, a standard tool icon is **5 grid spaces (`60px`)** wide/tall.
  - **Standard workflow tools:** Leave a **minimum clear gap of 5 grid spaces (`60px`, the width of one tool)** between adjacent tools (`>= 120px` / `10` grid spaces horizontal pitch; `120–132px` / `10–11` grid spaces vertical pitch) so icons and 2-line annotations never overlap.
  - **Interface tools (`AlteryxGuiToolkit.Questions.*`, `Action`, `Condition`, `ErrorMessage`):** Leave a **minimum clear gap of 9 grid spaces (`108px`)** between Interface tools (**`>= 168px` / `14` grid spaces** `x`-to-`x` / `y`-to-`y` pitch = `60px` tool + `108px` gap) so longer interface labels and action annotations never overlap.
  - **Enforcement rule:** For every pair of distinct workflow tool nodes, `max(|x2 - x1|, |y2 - y1|) >= 120` (and `>= 168` when both nodes are Interface tools) — verified automatically by `scripts/Test-DemoSuite.ps1`. Snap tool coordinates to the `12px` grid (`6 + 12k`, e.g., `x = 54, 174, 294, ...` for standard tools; `x = 54, 222, 390, ...` for Interface tools).
- **Functional Business Annotations:** Every tool must carry a concise, outcome-oriented business annotation (no raw technical jargon where a clear business action applies).
- **Explicitly Named Multi-Input Connections:** Rename every incoming connection on multi-input tools (such as `Union`) to clear business stream names (e.g., `SunSystems GL`, `Yardi RE GL`, `Matched & Variances`, `Unpaid Past-Due LPs`, `Unidentified Bank Cash`) rather than default `#1`, `#2`, `#3`.
- **No Backward Wires & Eliminate Wire Crossings (Mandatory):** Flow all wired connections strictly left-to-right (`destination.x >= origin.x`). **Never draw a visible wire going backward (`destination.x < origin.x`)** — if it is necessary or beneficial to route a connection backward (or for long cross-stage reference feeds such as FX rates, Master COA, HTML report shell, and secondary reporting taps), set **`Wireless="True"`** on the `<Connection>` element so primary financial/operational tracks stay straight, forward-flowing, and readable. Verified automatically by `scripts/Test-DemoSuite.ps1`.

## 5. Built-In Exception Reporting (`Message` Tool)

Place a native `AlteryxBasePluginsGui.Message.Message` tool on **every exception or unmatched stream** so live engine runs emit structured, actionable warnings in the Results log:

```xml
<Configuration>
  <When>Filter</When>
  <Filter>1=1</Filter>
  <Type>Warning</Type>
  <Priority>High</Priority>
  <Transient>False</Transient>
  <MessageExpression>"[Exception Category] " + [Key_Identifier] + ": " + [Exception_Reason]</MessageExpression>
</Configuration>
```

## 6. Populated `<MetaInfo>` on Every Workflow

Every `.yxmd` file — including `<Suite> Demo Overview.yxmd` — must populate `<MetaInfo>` completely:

```xml
<MetaInfo>
  <NameIsFileName value="False" />
  <Name>Workflow Display Title</Name>
  <Description>Concise audience-facing summary of the business workflow and deliverables.</Description>
  <RootToolName />
  <ToolVersion />
  <ToolInDb value="False" />
  <CategoryName>Domain Category</CategoryName>
  <SearchTags>alteryx, domain, keyword</SearchTags>
  <Author>Author Name</Author>
  <Company>Alteryx</Company>
  <Copyright>2026</Copyright>
</MetaInfo>
```

## 7. Formatted Excel Range Overwrite

When writing into a formatted executive/client Excel pack template (preserving summary formulas, styles, and charts), configure `DbFileOutput` with:

- `FileFormat="25"` (`.xlsx`)
- `OutputOption="Overwrite"` (Overwrite Sheet or Range)
- `PreserveFormat="True"`
- `SkipFieldNames="True"`
- Target explicit cell range in the relative file path, e.g.: `.\data\output\<Executive_Pack>.xlsx|||NAV_Data$B10:G45`

Always retain an untouched copy of the template in `.\data\template\` so `scripts/Reset-DemoEnvironment.ps1` can restore it before every live run.

## 8. Interactive HTML5 Report Generation (`HTMLReport` Tool — Primary; Native Fallback)

### Primary Method: HTML Report Tool (`alteryx-html-report`) — Mandatory When Installed

Whenever `HTMLReport_*` (from [`Akaizoku/alteryx-html-report`](https://github.com/Akaizoku/alteryx-html-report)) is installed locally, **always** use it to generate every interactive HTML5 executive report in **Custom HTML Template mode** (`<ReportMode>template</ReportMode>`). Connect the primary reporting data stream directly to its `Input` anchor and compute KPIs, charts, and summaries client-side in `report_shell.html` from `{{JSON_DATA}}` — replacing the legacy 6-tool `\0` pipeline with a single clean output tool:

```xml
<Node ToolID="80">
  <GuiSettings Plugin="HTMLReport_1_0_0">
    <Position x="1506" y="702" />
  </GuiSettings>
  <Properties>
    <Configuration>
      <ReportMode>template</ReportMode>
      <TemplatePath isWorkflowDependency="True">.\data\template\report_shell.html</TemplatePath>
      <OutputPath>.\data\output\Executive_Report.html</OutputPath>
      <ReportTitle>Executive Report Title</ReportTitle>
      <PlaceholderToken>{{JSON_DATA}}</PlaceholderToken>
      <GroupField />
      <PrettyJson>False</PrettyJson>
    </Configuration>
    <Annotation DisplayMode="0">
      <Name />
      <AnnotationText>Generate interactive HTML5 executive report</AnnotationText>
      <DefaultAnnotationText />
      <Left value="False" />
    </Annotation>
    <SdkSettings Manifest="True" Language="Python" PluginDir="HTMLReport_1_0_0" Transport="arrow">
      <CustomParameters>
        <Version Value="2.6.1" />
        <ToolVersion Value="1.0.0" />
        <WritesOutputData Value="true" />
      </CustomParameters>
      <InputConnections>
        <Connection AllowMultiple="False" Label="" Name="Input" Optional="True" Type="Connection" />
      </InputConnections>
      <OutputConnections />
    </SdkSettings>
  </Properties>
  <EngineSettings EngineDll="SdkEnginePlugin.dll" EngineDllEntryPoint="SdkEnginePlugin" />
</Node>
```

- Replace `HTMLReport_1_0_0` (both `Plugin` and `PluginDir`) and `ToolVersion` with the latest locally installed version detected in Section 1.
- Supported template tokens in `report_shell.html`: `{{JSON_DATA}}` (type-aware, script-safe JSON array), `{{REPORT_TITLE}}`, `{{GENERATED_AT}}`, `{{ROW_COUNT}}`, `{{COLUMN_COUNT}}`, and `{{GROUP_VALUE}}`.
- For optional secondary per-entity / per-region reports, you may also use `<ReportMode>builtin</ReportMode>` and/or set `<GroupField>Region</GroupField>` with `{group}` in `<OutputPath>`.

### Fallback Method: Native `\0` Pipeline (Only When `HTMLReport` Is Not Installed)

Only if `HTMLReport_*` is not installed and the user declines installing the `.yxi`, fall back to the 100% native pipeline:

1. **`Input Data` (`report_shell.html`):** Read `.\data\template\report_shell.html` with `\0` delimiter (no delimiter), `FirstRowData="True"`, UTF-8 (`CodePage="65001"`), and large field length.
2. **`Summarize`:** Concatenate all template lines with `\n` (`Concat` action) into a single `HTML_Template` string.
3. **JSON Payload Branches:** Build live JSON object strings per record via `Formula`, then aggregate each dataset into a JSON array string (`[` + `Summarize Concat` with `,` + `]`).
4. **`Append Fields`:** Attach the aggregated JSON array fields (and KPI/summary values) onto the single `HTML_Template` row.
5. **`Formula`:** Use `Replace([HTML_Template], "{{PLACEHOLDER}}", [JSON_Payload])` to inject every live dataset into the shell.
6. **`Output Data`:** Write `.\data\output\<Interactive_Report>.html` with `\0` delimiter, UTF-8 (`CodePage="65001"`), `HeaderRow="False"`, `ForceQuotes="False"`.

## 9. Live FX Rates Integration (`ECB` for EUR / `BoE` for GBP)

Whenever a demo workflow requires foreign exchange rates, route strictly by the demo's **reference / reporting currency**:

| Reference / Base Currency | Required Macro (When Installed) | Repository |
| :--- | :--- | :--- |
| **`EUR`** | **ECB Euro FX Reference Rates** (`ECB_Euro_FX_Reference_Rates_*\ECB Euro FX Reference Rates.yxmc`) | [`Akaizoku/alteryx-ecb-fx-rates`](https://github.com/Akaizoku/alteryx-ecb-fx-rates) |
| **`GBP`** | **BoE Spot Rates** (`BoE_Spot_Rates_*\BoE Spot Rates.yxmc`) | [`Akaizoku/alteryx-boe-fx-rates`](https://github.com/Akaizoku/alteryx-boe-fx-rates) |
| **Other (e.g., `USD`)** | Cross-rate via ECB/BoE if appropriate, or a deterministic dummy FX table if offline/non-EUR/GBP | — |

### Exact XML Contracts

Both macros have **no input anchor** (standalone connector) and emit their table on **`Connection="Output"`** with schema `Date` (`Date`), `Currency` (`String`), `Rate` (`Double`), quoted as **`1 Base = X Foreign`** (so converting a foreign amount into the base currency divides by `Rate`: `[Amount_Foreign] / [Rate]`).

- **ECB Euro FX Reference Rates (`EUR` base):**

```xml
<Node ToolID="12">
  <GuiSettings Plugin="ECB Euro FX Reference Rates.yxmc">
    <Position x="78" y="822" />
  </GuiSettings>
  <Properties>
    <Configuration>
      <Value name="Radio Button Daily">True</Value>
      <Value name="Radio Button Period">False</Value>
      <Value name="Date Start">2026-01-01</Value>
      <Value name="Date End">2026-03-31</Value>
      <Value name="Check Box Currency">False</Value>
      <Value name="List Box Currency">"USD","GBP","CHF"</Value>
      <Value name="Check Box EUR">True</Value>
    </Configuration>
    <Annotation DisplayMode="0">
      <Name />
      <AnnotationText>Fetch live ECB EUR FX reference rates</AnnotationText>
      <DefaultAnnotationText />
      <Left value="False" />
    </Annotation>
    <Dependencies>
      <Implicit />
    </Dependencies>
  </Properties>
  <EngineSettings Macro="ECB_Euro_FX_Reference_Rates_1_0_0\ECB Euro FX Reference Rates.yxmc" />
</Node>
```

- **BoE Spot Rates (`GBP` base):**

```xml
<Node ToolID="12">
  <GuiSettings Plugin="BoE Spot Rates.yxmc">
    <Position x="78" y="822" />
  </GuiSettings>
  <Properties>
    <Configuration>
      <Value name="Radio Button Daily">True</Value>
      <Value name="Radio Button Period">False</Value>
      <Value name="Date Start">2026-01-01</Value>
      <Value name="Date End">2026-03-31</Value>
      <Value name="Drop Down Rate">Daily</Value>
      <Value name="Check Box Currency">False</Value>
      <Value name="List Box Currency">"EUR","USD"</Value>
      <Value name="Check Box GBP">True</Value>
    </Configuration>
    <Annotation DisplayMode="0">
      <Name />
      <AnnotationText>Fetch live BoE GBP spot FX rates</AnnotationText>
      <DefaultAnnotationText />
      <Left value="False" />
    </Annotation>
    <Dependencies>
      <Implicit />
    </Dependencies>
  </Properties>
  <EngineSettings Macro="BoE_Spot_Rates_1_0_0\BoE Spot Rates.yxmc" />
</Node>
```

- Always set `<Value name="Check Box EUR">True</Value>` (ECB) or `<Value name="Check Box GBP">True</Value>` (BoE) so base-currency rows join 1:1 cleanly without nulls.
- For multi-period historical demos, switch `Radio Button Daily` to `False` and `Radio Button Period` to `True` with the dataset's `Date Start` / `Date End` (or use `Daily` latest spot rates if converting at a single valuation date).
- Replace `1_0_0` with the installed versioned folder detected in Section 1, and run/inspect the live output during Gate 2 to confirm column names and quote direction.

## 10. Workflow Group (`.yxwg`)

Name the group `<Suite> Demo.yxwg` (`<Suite>` = simplified client name for customer-branded demos, or target domain/area for generic demos) at the repository root and list all workflows using **100% relative paths** in presentation order (**Overview first**):

```xml
<?xml version="1.0"?>
<AlteryxDocument yxmdVer="2024.2">
  <documents>
    <document file=".\<Suite> Demo Overview.yxmd" />
    <document file=".\<Use Case A Title>\<Use Case A Title>.yxmd" />
    <document file=".\<Use Case B Title>\<Use Case B Title>.yxmd" />
  </documents>
</AlteryxDocument>
```
