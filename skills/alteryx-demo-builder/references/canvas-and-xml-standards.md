# Demo Suite Workflow Canvas & XML Delta Standards

Demo-specific extensions layered on top of **`/alteryx-workflow-builder`** (`skills/alteryx-workflow-builder/references/canvas-and-xml-standards.md`).

> [!IMPORTANT]
> All core `.yxmd` workflow formatting rules — AMP/E2 engine settings, `ToolContainer` alignment (`12×12` whitespace spacers, minimum 1-grid-space / `12px` container gaps), `<Shape shape="3" />` on all `TextBox`es, non-truncating comment sizing, tool spacing (`5` grid spaces / `120px` standard; `9` grid spaces / `168px` Interface), forward-only wire hygiene (`Wireless="True"`), `Message` exception warnings, complete `<MetaInfo>`, and formatted Excel range overwrite — are owned by **`/alteryx-workflow-builder`** and remain mandatory for every demo workflow. This document specifies only the **demo-suite delta**.

## 1. Approved Custom `.yxi` Tools (Demo Suite Mandatory When Installed)

In addition to native Alteryx Designer tools, demo workflows **must** use these approved companion `.yxi` tools whenever they are installed locally:

- **Interactive HTML Reports:** [HTML Report](https://github.com/Akaizoku/alteryx-html-report) (`HTMLReport_*`)
- **EUR Reference FX Rates:** [ECB Euro FX Reference Rates](https://github.com/Akaizoku/alteryx-ecb-fx-rates) (`ECB_Euro_FX_Reference_Rates_*`)
- **GBP Reference FX Rates:** [BoE Spot Rates](https://github.com/Akaizoku/alteryx-boe-fx-rates) (`BoE_Spot_Rates_*`)

Detect the exact installed versioned folder names before authoring XML (never hardcode a version suffix without checking):

```powershell
$toolRoots = @("$env:APPDATA\Alteryx\Tools", "C:\ProgramData\Alteryx\Tools") | Where-Object { Test-Path $_ }
Get-ChildItem $toolRoots -Directory -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -match '^(HTMLReport|ECB_Euro_FX_Reference_Rates|BoE_Spot_Rates)_' } |
  Sort-Object Name -Descending | Select-Object Name, FullName
```

## 2. Demo Header Stack & `summary.html` Explorer Box Delta

For demo use-case `.yxmd` workflows, align the `1200px` header stack at `x="54"`, insert the standalone `1200×336` `HtmlBox` (`.\summary.html`) directly beneath the Subtitle, and shift all **5 uniform stage `ToolContainer`s** down to **`y="557"`** (with stage comment `TextBox`es at **`y="606"`** and first row of tools at `y >= 606 + maxCommentHeight + 20`, e.g., `y="690"` or `y="702"`):

| Element | ToolID / Plugin | Exact Coordinates | Demo-Specific Configuration |
| :--- | :--- | :--- | :--- |
| **Banner** | `ToolID 1` (`TextBox` with `BG_Image`) | `x="54" y="54" width="1200" height="60"` | Exact `20:1` aspect ratio; `<Shape shape="3" />`; matches `overview.html` (co-branded `alteryx \| [Client Emblem] Client Name` for company-branded demos, or pure `alteryx` / `alteryx \| <Domain>` for generic demos) |
| **Title** | `ToolID 2` (`TextBox`) | `x="54" y="126" width="1200" height="40"` | `Inter 24pt Bold`, `Slate #1E1E1E`, `<Shape shape="3" />` |
| **Subtitle** | `ToolID 3` (`TextBox`) | `x="54" y="174" width="1200" height="28"` | `Inter 9.75pt Regular`, `Slate #1E1E1E`, `<Shape shape="3" />` |
| **Standalone Embedded Brief** | `AlteryxGuiToolkit.HtmlBox.HtmlBox` | `x="54" y="210" width="1200" height="336"` | Placed directly below Subtitle with **no wrapping container**; `<URL>.\summary.html</URL>`; `<HideAddressBar value="True" />`; zero scrollbars at normal zoom |
| **5 Stage `ToolContainer`s** | `AlteryxGuiToolkit.ToolContainer.ToolContainer` | Top `y="557"`, comments at `y="606"` | All 5 containers share identical top (`y="557"`) and bottom positions via `12×12` whitespace spacer comments (`<Shape shape="3" />`), with `>= 12px` clear gap per `/alteryx-workflow-builder` |

### Overview Workflow (`<Suite> Demo Overview.yxmd`)

- Embeds `.\overview.html` inside a standalone `AlteryxGuiToolkit.HtmlBox.HtmlBox` sized `width="1200" height="1092"` with `<HideAddressBar value="True" />` so the entire executive menu renders with zero scrollbars.
- Includes populated `<MetaInfo>` with `<NameIsFileName value="False" />`.

### Excel Template Backup (Reset Support)

When using formatted Excel range overwrite (per `/alteryx-workflow-builder` Section 7), always retain an untouched copy of the template in `.\data\template\` so `scripts/Reset-DemoEnvironment.ps1` can restore it before every live run.

## 3. Interactive HTML Report Generation (`HTMLReport` Tool — Primary; Native Fallback)

### Primary Method: HTML Report Tool (`alteryx-html-report`) — Mandatory When Installed

Whenever `HTMLReport_*` (from [`Akaizoku/alteryx-html-report`](https://github.com/Akaizoku/alteryx-html-report)) is installed locally, **always** use it to generate every interactive HTML executive report in **Custom HTML Template mode** (`<ReportMode>template</ReportMode>`). Connect the primary reporting data stream directly to its `Input` anchor and compute KPIs, charts, and summaries client-side in `report_shell.html` from `{{JSON_DATA}}` — replacing the legacy 6-tool `\0` pipeline with a single clean output tool:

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
      <AnnotationText>Generate interactive HTML executive report</AnnotationText>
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

## 4. Live FX Rates Integration (`ECB` for EUR / `BoE` for GBP)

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

## 5. Workflow Group (`.yxwg`)

Name the group `<Suite> Demo.yxwg` (`<Suite>` = simplified company name for company-branded demos, or target domain/area for generic demos) at the repository root and list all workflows using **100% relative paths** in presentation order (**Overview first**):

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
