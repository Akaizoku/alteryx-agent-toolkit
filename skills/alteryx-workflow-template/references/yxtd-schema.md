# Alteryx `.yxtd` Workflow Template XML & 8px Grid Reference

An Alteryx Designer Desktop workflow template (`.yxtd`) is an `<AlteryxDocument>` XML file with `<IsTemplate value="True" />` and a `<Template>` metadata block inside `<Properties>`.

---

## 1. 8px Modular Grid & 12-Column (`1200px`) Canvas Geometry

All node coordinates and dimensions align to the **Alteryx 8px modular spacing system** across a `1200px` (`150 × 8px` = `12 × 100px`) horizontal canvas starting at `x="56"` (`7 × 8px`):

| Node | `ToolID` | Plugin | `x` | `y` | `width` | `height` | Notes |
|:---|:---|:---|:---|:---|:---|:---|:---|
| **Header Banner** | `1` | `AlteryxGuiToolkit.TextBox.TextBox` | `56` | `56` | `1200` | `60` | Exact `20:1` ratio for `1920×96` `BG_Image` |
| **Workflow Title** | `2` | `AlteryxGuiToolkit.TextBox.TextBox` | `56` | `128` | `1200` | `40` | `Inter` (or `Arial`) `24pt` Bold (`style="1"`), `Slate` (`30,30,30`), `Shape="3"`, `Justification="3"` |
| **Description** | `3` | `AlteryxGuiToolkit.TextBox.TextBox` | `56` | `176` | `1200` | `24` | `Inter` (or `Arial`) `9.75pt` Regular (`style="0"`), `Slate` (`30,30,30`), `Shape="3"`, `Justification="3"` |
| **Stage 1: Data input** | `4` | `AlteryxGuiToolkit.ToolContainer.ToolContainer` | `56` | `216` | `168` | `376` | Children `5`, `6`; `AnnotationText="Data ingestion"` |
| **Stage 2: Data preparation** | `9` | `AlteryxGuiToolkit.ToolContainer.ToolContainer` | `248` | `216` | `288` | `376` | Children `7`, `8`; `24px` gutter from Stage 1 |
| **Stage 3: Data transformation** | `15` | `AlteryxGuiToolkit.ToolContainer.ToolContainer` | `560` | `216` | `272` | `376` | Children `13`, `14`; `24px` gutter from Stage 2 |
| **Stage 4: Data formatting** | `12` | `AlteryxGuiToolkit.ToolContainer.ToolContainer` | `856` | `216` | `208` | `376` | Children `10`, `11`; `24px` gutter from Stage 3 |
| **Stage 5: Data output** | `18` | `AlteryxGuiToolkit.ToolContainer.ToolContainer` | `1088` | `216` | `168` | `376` | Children `16`, `17`; `24px` gutter from Stage 4 (`1088 + 168 = 1256 = 56 + 1200`) |

> **Banner-Only Layout (`--layout banner-only`):** Includes only **Node 1** (`ToolID="1"`), used for lightweight live-coding or demo canvases (such as `Live Demo.yxtd`).

---

## 2. Why `ToolContainer`s Contain Two Child Spacer `TextBox` Nodes

Alteryx Designer Desktop dynamically computes a `ToolContainer`'s visual bounds from the bounding box of its `<ChildNodes>` plus `<Style Margin="24" />` (and its `24px` caption bar). An empty `<ToolContainer>` collapses to a tiny box when opened in Designer.

To keep each stage container pre-sized to `(X, Y, W, H)` in a template, each `ToolContainer` contains two invisible `12×12` spacer `TextBox` nodes (`<Shape shape="3" />` / None, with a single whitespace character `<Text><![CDATA[ ]]></Text>` rather than an empty `<Text />` element so Alteryx Designer does not reject or collapse empty comment text):
- **Top-left spacer child:** `x = X + 24`, `y = Y + 48`, `width = "12"`, `height = "12"`
- **Bottom-right spacer child:** `x = X + W - 36`, `y = Y + H - 36`, `width = "12"`, `height = "12"`

> **Comment Shape Rule:** Always set `<Shape shape="3" />` (**None**) on every `TextBox` comment that contains text (Title, Description, or stage comments).

---

## 3. Complete `.yxtd` XML Structure

```xml
<?xml version="1.0" encoding="UTF-8"?>
<AlteryxDocument yxmdVer="2024.1" RunE2="T">
  <Nodes>
    <!-- Node 1: Header Banner with base64 1920x96 PNG -->
    <Node ToolID="1">
      <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
        <Position x="56" y="56" width="1200" height="60" />
      </GuiSettings>
      <Properties>
        <Configuration>
          <Text />
          <Font name="Inter" size="20.25" style="1" />
          <TextColor name="White" />
          <FillColor r="30" g="30" b="30" />
          <Shape shape="0" />
          <Justification Justification="4" />
          <BG_Image><!-- base64-encoded 1920x96 PNG --></BG_Image>
        </Configuration>
        <Annotation DisplayMode="0">
          <Name />
          <DefaultAnnotationText />
          <Left value="False" />
        </Annotation>
      </Properties>
    </Node>
    <!-- Nodes 2, 3 (Title, Description) and Stage ToolContainers (4, 9, 12, 15, 18) -->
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
      <Name>Advanced Analytics</Name>
      <Description />
      <RootToolName />
      <ToolVersion />
      <ToolInDb value="False" />
      <CategoryName />
      <SearchTags />
      <Author />
      <Company>Alteryx</Company>
      <Copyright>2026</Copyright>
      <DescriptionLink actual="" displayed="" />
      <Example>
        <Description />
        <File />
      </Example>
      <WorkflowId value="00000000-0000-0000-0000-000000000000" />
      <Telemetry>
        <PreviousWorkflowId value="00000000-0000-0000-0000-000000000000" />
        <OriginWorkflowId value="00000000-0000-0000-0000-000000000000" />
      </Telemetry>
      <PlatformWorkflowId value="" />
    </MetaInfo>
    <Template>
      <Owner>Alteryx</Owner>
      <FileName>Advanced Analytics.yxtd</FileName>
      <TemplateImage><!-- base64-encoded 160x82 PNG --></TemplateImage>
      <Description>Advanced Analytics workflow template with banner</Description>
    </Template>
    <Events>
      <Enabled value="True" />
    </Events>
  </Properties>
</AlteryxDocument>
```

---

## 4. Data Model & Field-Level Lineage

The generator pipeline ([New-AlteryxWorkflowTemplate.ps1](../scripts/New-AlteryxWorkflowTemplate.ps1) and [generate_template.py](../scripts/generate_template.py)) combines **user CLI inputs**, **Alteryx Brand Guidelines design tokens**, **bundled static assets**, and **system-generated values** to produce the two embedded base64 PNG payloads and every XML element/attribute in the output `.yxtd` document.

### High-Level Lineage Diagram

```mermaid
flowchart LR
  subgraph Inputs["1. Source Inputs"]
    U_Name["Name (Required)"]
    U_Out["OutputPath"]
    U_Layout["Layout (standard | banner-only)"]
    U_Theme["Theme (dark | light)"]
    U_Accent["Accent (ocean | sunrise | orchid | sunflower | mint)"]
    U_Font["Font (Inter | Arial)"]
    U_Tagline["Tagline (Optional)"]
    U_Title["Title"]
    U_Desc["Description"]
    U_TDesc["TemplateDescription"]
    U_Stages["Stages[]"]
    U_CBorder["ContainerBorder (slate | ocean)"]
    U_Meta["Owner / Company / Copyright / YxmdVer"]
    A_Logo["assets/alteryx-wordmark.png"]
    B_Tokens["Brand Palette & 8px Grid Constants"]
    S_Sys["System UUIDs & File System"]
  end

  subgraph Transforms["2. Rendering & Layout Engine"]
    R_Banner["1920×96 PNG Renderer (BG_Image)"]
    R_Thumb["160×82 PNG Renderer (TemplateImage)"]
    L_Grid["8px / 1200px Stage Layout Calculator"]
  end

  subgraph Outputs["3. Output .yxtd XML Targets"]
    O_Doc["AlteryxDocument (@yxmdVer, @RunE2)"]
    O_N1["Node 1: Header Banner TextBox (BG_Image, FillColor, TextColor, Font)"]
    O_N2["Node 2: Title TextBox (Text, Font, TextColor)"]
    O_N3["Node 3: Description TextBox (Text, Font, TextColor)"]
    O_Containers["Nodes 4..N: Stage ToolContainers & Spacer Child TextBoxes"]
    O_MetaInfo["Properties/MetaInfo (Name, Company, Copyright, WorkflowId, Telemetry)"]
    O_Template["Properties/Template (Owner, FileName, TemplateImage, Description)"]
  end

  U_Name --> R_Banner
  U_Name --> R_Thumb
  U_Name --> O_MetaInfo
  U_Name --> U_Out
  U_Name --> U_TDesc

  U_Theme --> R_Banner
  U_Theme --> R_Thumb
  U_Theme --> O_N1

  U_Accent --> R_Banner
  U_Accent --> R_Thumb

  U_Font --> R_Banner
  U_Font --> R_Thumb
  U_Font --> O_N1
  U_Font --> O_N2
  U_Font --> O_N3
  U_Font --> O_Containers

  U_Tagline --> R_Banner
  A_Logo --> R_Banner
  B_Tokens --> R_Banner
  B_Tokens --> R_Thumb
  B_Tokens --> L_Grid
  B_Tokens --> O_N1
  B_Tokens --> O_N2
  B_Tokens --> O_N3
  B_Tokens --> O_Containers

  R_Banner --> O_N1
  R_Thumb --> O_Template

  U_Layout --> O_N2
  U_Layout --> O_N3
  U_Layout --> L_Grid

  U_Title --> O_N2
  U_Desc --> O_N3
  U_Stages --> L_Grid
  U_CBorder --> O_Containers
  L_Grid --> O_Containers

  U_Out --> O_Template
  U_TDesc --> O_Template
  U_Meta --> O_Doc
  U_Meta --> O_MetaInfo
  U_Meta --> O_Template
  S_Sys --> O_MetaInfo
```

---

### Detailed Field Mapping & Lineage Table

| Field / Input Name | Required | Type & Allowed Values | Default Value | Source / Origin | Transformation / Derivation Logic | Target `.yxtd` Output XPath / Element / Pixel Layer |
|:---|:---|:---|:---|:---|:---|:---|
| `Name` (`--name`, `-n`) | **Yes** | `string` | — | User CLI input | 1. Auto-scales font size (`34px` → `27px` on banner; `11.5px` → `8.5px` on thumbnail) based on character length.<br>2. XML-escaped for metadata.<br>3. Seeds default `OutputPath` and `TemplateDescription` when omitted. | • `Node[@ToolID='1']/.../BG_Image` (right category block text)<br>• `Properties/Template/TemplateImage` (centered label)<br>• `Properties/MetaInfo/Name`<br>• `Properties/Template/FileName` (when `OutputPath` omitted)<br>• `Properties/Template/Description` (when `TemplateDescription` omitted) |
| `OutputPath` (`--output`, `-o`) | No | `path` | `./<Name>.yxtd` | User CLI input or derived from `Name` | Resolves directory/filename; leaf filename (`Split-Path -Leaf` / `Path.name`) is extracted and XML-escaped. | • Output `.yxtd` file on disk<br>• `Properties/Template/FileName` |
| `Layout` (`--layout`) | No | `enum`: `standard`, `banner-only` | `standard` | User CLI input | Controls conditional emission of `Node ToolID="2"` (Title), `Node ToolID="3"` (Description), and `ToolContainer` stage nodes (`ToolID >= 4`). | • `Nodes/Node[@ToolID='2']`<br>• `Nodes/Node[@ToolID='3']`<br>• `Nodes/Node[@ToolID='4'..'18']` (and `<ChildNodes>`) |
| `Theme` (`--theme`) | No | `enum`: `dark`, `light` | `dark` | User CLI input + Brand palette | Maps `dark` → `Slate #1E1E1E` (`30,30,30`) background, `Snow #FFFFFF` wordmark/text, `#2A2A2A`/`#333333` geometric shapes; maps `light` → `Dove #F0F0F0` (`240,240,240`) background, `Slate #1E1E1E` wordmark/text, `#E2E2E2`/`#D6D6D6` shapes. | • `Node[@ToolID='1']/.../BG_Image` (canvas fill, wordmark tint, shape & grid alphas)<br>• `Node[@ToolID='1']/.../FillColor` (`@r`, `@g`, `@b`)<br>• `Node[@ToolID='1']/.../TextColor` (`@name="White"` or `r="30" g="30" b="30"`)<br>• `Properties/Template/TemplateImage` (background fill & grid) |
| `Accent` (`--accent`) | No | `enum`: `ocean`, `sunrise`, `orchid`, `sunflower`, `mint` | `ocean` | User CLI input + Brand palette | Maps category block fill & contrast-safe text color:<br>• `ocean` (`#006FE5`) → `Snow` (`#FFFFFF`) text + 45° `Sunrise` corner bar<br>• `orchid` (`#F569FF`), `sunflower` (`#FFC500`), `mint` (`#00F2A2`) → `Slate` (`#1E1E1E`) text + 45° `Sunrise` corner bar<br>• `sunrise` (`#FFC500` → `#F569FF` 45°) → `Slate` (`#1E1E1E`) text + `Ocean` (`#006FE5`) corner bar | • `Node[@ToolID='1']/.../BG_Image` (category block `1312,16,608,64`, corner accent bar `1264,72,96,12`, and label text color)<br>• `Properties/Template/TemplateImage` (category bar `10,30,150,24`, corner bar `0,50,22,5`, and label text color) |
| `Font` (`--font`) | No | `enum`: `Inter`, `Arial` | `Inter` | User CLI input + OS Font Registry | Checks installed system fonts for `Inter` (falling back to `Arial` during PNG rasterization if missing); writes chosen font name to XML `<Font name="..."/>`. | • `Node[@ToolID='1']/.../BG_Image` (banner title & tagline glyphs)<br>• `Properties/Template/TemplateImage` (thumbnail title glyphs)<br>• `Node[@ToolID='1']/.../Font/@name`<br>• `Node[@ToolID='2']/.../Font/@name`<br>• `Node[@ToolID='3']/.../Font/@name`<br>• `Node[@ToolID='4'..'18']/ChildNodes/Node/.../Font/@name` |
| `Tagline` (`--tagline`) | No | `string` | `""` (empty) | User CLI input | When non-empty, draws a `1.5pt` vertical pipe (`|`) at `x = 40 + logoW + 24` (`24px` = `1×` width of `"x"`) and renders `<Tagline>` at `14px` to the right of the pipe. | • `Node[@ToolID='1']/.../BG_Image` (left text lockup beside wordmark) |
| `Title` (`--title`) | No | `string` | `"Title"` | User CLI input | XML-escaped and placed in Node 2 (`24pt` Bold, `Slate #1E1E1E` on `Snow #FFFFFF`). Only emitted when `Layout == "standard"`. | • `Nodes/Node[@ToolID='2']/Properties/Configuration/Text` |
| `Description` (`--description`) | No | `string` | `"Description"` | User CLI input | XML-escaped and placed in Node 3 (`9.75pt` Regular, `Slate #1E1E1E` on `Snow #FFFFFF`). Only emitted when `Layout == "standard"`. | • `Nodes/Node[@ToolID='3']/Properties/Configuration/Text` |
| `TemplateDescription` (`--template-description`) | No | `string` | `"<Name> workflow template with banner"` | User CLI input or derived from `Name` | XML-escaped and written to the Designer template gallery description element. | • `Properties/Template/Description` |
| `Stages` (`--stages`) | No | `string[]` (CSV) | `["Data input", "Data preparation", "Data transformation", "Data formatting", "Data output"]` | User CLI input | • Default 5 stages map to canonical widths (`168, 288, 272, 208, 168`) and `ToolID`s (`4, 9, 12, 15, 18`), with Stage 1 `AnnotationText="Data ingestion"`.<br>• Custom stage counts partition `1200px - 24px × (N - 1)` into 8px-aligned widths at `y="216"`, `height="376"`, and compute two `12×12` child spacer `TextBox` nodes (`c1 = (X+24, Y+48)`, `c2 = (X+W-36, Y+H-36)`) per container. | • `Nodes/Node[@ToolID]/GuiSettings/Position` (`@x`, `@y`, `@width`, `@height`)<br>• `Nodes/Node[@ToolID]/Properties/Configuration/Caption`<br>• `Nodes/Node[@ToolID]/Properties/Annotation/AnnotationText`<br>• `Nodes/Node[@ToolID]/ChildNodes/Node/GuiSettings/Position` |
| `ContainerBorder` (`--container-border`) | No | `enum`: `slate`, `ocean` | `slate` | User CLI input + Brand palette | Maps `slate` → `#1E1E1E`, `ocean` → `#006FE5`; paired with `Dove #F0F0F0` container `FillColor`, `Transparency="25"`, and `Margin="24"`. | • `Nodes/Node[@ToolID]/Properties/Configuration/Style/@TextColor`<br>• `Nodes/Node[@ToolID]/Properties/Configuration/Style/@BorderColor`<br>• `Nodes/Node[@ToolID]/Properties/Configuration/Style/@FillColor` (`#F0F0F0`) |
| `Owner` (`--owner`) | No | `string` | Current OS username (fallback: `"Alteryx"`) | User CLI input or OS environment | XML-escaped and written to template metadata. | • `Properties/Template/Owner` |
| `Company` (`--company`) | No | `string` | `"Alteryx"` | User CLI input | XML-escaped and written to workflow metadata. | • `Properties/MetaInfo/Company` |
| `Copyright` (`--copyright`) | No | `string` | `"2026"` | User CLI input | XML-escaped and written to workflow metadata. | • `Properties/MetaInfo/Copyright` |
| `YxmdVer` (`--yxmd-ver`) | No | `string` | `"2024.1"` | User CLI input | Written to root `<AlteryxDocument>` version attribute. | • `AlteryxDocument/@yxmdVer` |
| `alteryx-wordmark.png` | **Yes** (Bundled) | `919×272` RGBA PNG | `skills/.../assets/alteryx-wordmark.png` | Bundled brand asset | Alpha channel (`A`) is extracted and RGB channels are dynamically tinted to `Snow` (`255,255,255`) for `dark` theme or `Slate` (`30,30,30`) for `light` theme; scaled to `135×40px` at `(40, 28)` (`>= 1×` `"x"`-height clear space). | • `Node[@ToolID='1']/.../BG_Image` (left monochrome wordmark) |
| `WorkflowId` & `OriginWorkflowId` | Auto | `UUID v4` | New random GUIDs | System (`[Guid]::NewGuid()` / `uuid.uuid4()`) | Generates one fresh UUID for `WorkflowId` and one for `PreviousWorkflowId` + `OriginWorkflowId`. | • `Properties/MetaInfo/WorkflowId/@value`<br>• `Properties/MetaInfo/Telemetry/PreviousWorkflowId/@value`<br>• `Properties/MetaInfo/Telemetry/OriginWorkflowId/@value` |
