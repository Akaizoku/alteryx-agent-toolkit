# Macro XML and Interface Patterns

Concrete XML snippets and checklists for building standalone Alteryx macros (`.yxmc`) compliant with `alteryx-macro-builder`.

## 1. Canvas Header Stack (`1200px` Width, `8px` Grid)

Align the banner (`Node 1`), canvas icon (`TextBox`), Title (`Node 2`), and Description (`Node 3`) so their right edge lands cleanly at `x="1256"` (`56 + 1200 = 144 + 1112 = 1256`):

```xml
<!-- Banner (1920x96 BG_Image at 20:1 aspect ratio) -->
<Node ToolID="1">
  <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
    <Position x="56" y="54" width="1200" height="60" />
  </GuiSettings>
  <Properties>
    <Configuration>
      <Text />
      <Font name="Inter" size="9.75" style="0" />
      <TextColor name="Black" />
      <FillColor name="White" />
      <Shape shape="3" />
      <Justification Justification="4" />
      <BG_Image><!-- 1920x96 base64 PNG from /alteryx-workflow-template --></BG_Image>
    </Configuration>
    <Annotation DisplayMode="0">
      <Name />
      <DefaultAnnotationText />
      <Left value="False" />
    </Annotation>
  </Properties>
</Node>

<!-- Canvas Icon (256x256 RGBA PNG) -->
<Node ToolID="4">
  <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
    <Position x="56" y="126" width="72" height="72" />
  </GuiSettings>
  <Properties>
    <Configuration>
      <Text />
      <Font name="Inter" size="9.75" style="0" />
      <TextColor name="Black" />
      <FillColor name="White" />
      <Shape shape="3" />
      <Justification Justification="4" />
      <BG_Image><!-- 256x256 base64 RGBA PNG --></BG_Image>
    </Configuration>
    <Annotation DisplayMode="0">
      <Name />
      <DefaultAnnotationText />
      <Left value="False" />
    </Annotation>
  </Properties>
</Node>

<!-- Title shifted to x="144", width="1112" -->
<Node ToolID="2">
  <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
    <Position x="144" y="126" width="1112" height="40" />
  </GuiSettings>
  <Properties>
    <Configuration>
      <Text>Macro Display Name</Text>
      <Font name="Inter" size="24" style="1" />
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

<!-- Description shifted to x="144", width="1112" -->
<Node ToolID="3">
  <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
    <Position x="144" y="170" width="1112" height="28" />
  </GuiSettings>
  <Properties>
    <Configuration>
      <Text>Concise one-line summary of what this macro does.</Text>
      <Font name="Inter" size="9.75" style="0" />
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
```

## 2. Standard Stage `ToolContainer` Styling

Use `Dove` (`#F0F0F0`) fill, `Slate` (`#1E1E1E`) text and border, `Transparency="25"`, and `Margin="24"` across the four standard macro containers (`Interface`, `Data input`, `Data processing`, `Data output`):

```xml
<Style TextColor="#1e1e1e" FillColor="#f0f0f0" BorderColor="#1e1e1e" Transparency="25" Margin="24" />
```

**Container, Interface & Tool Spacing:** On Alteryx Designer's `12px` grid, leave at least **2 grid spaces (`24px`)** of empty space between adjacent `ToolContainer` outer borders (horizontally and vertically, accounting for `Margin="24"` expansion around `<ChildNodes>`) so containers never overlap. Separate **Interface tools** (`AlteryxGuiToolkit.Questions.*`, `Action`, `Condition`, `ErrorMessage`) by a **minimum of 9 grid spaces (`108px` clear gap → `>= 168px` / `14` grid spaces pitch)** and standard tools by at least **5 grid spaces (`60px` clear gap → `>= 120px` / `10` grid spaces pitch)** so annotations never overlap.

**Comment & Container-Alignment Spacer `TextBox` Rules:** Always set `<Shape shape="3" />` (**None**) on every `TextBox` comment that contains text. When placing an empty `TextBox` solely to align or size `ToolContainer`s, set `<Shape shape="3" />`, `width="12" height="12"`, and `<Text><![CDATA[ ]]></Text>` (a single whitespace character) instead of an empty `<Text />` element.

## 3. Schema-Agnostic `MacroInput` and `MacroOutput`

```xml
<!-- MacroInput with namespaced dummy field and empty anchor abbreviation -->
<Configuration>
  <UseFileInput value="False" />
  <Name>Input</Name>
  <Abbrev />
  <ShowFieldMap value="False" />
  <Optional value="True" />
  <TextInput>
    <Configuration>
      <NumRows value="1" />
      <Fields>
        <Field name="__dummy_<macro_slug>" />
      </Fields>
      <Data>
        <r>
          <c>placeholder</c>
        </r>
      </Data>
    </Configuration>
  </TextInput>
</Configuration>

<!-- MacroOutput with empty anchor abbreviation -->
<Configuration>
  <Name>Output</Name>
  <Abbrev />
</Configuration>
```

Also ensure `<RuntimeProperties>` enables dynamic output fields:

```xml
<MacroDynamicOutputFields value="True" />
```

## 4. Namespaced Pass-Through `Select` & Action Caveat

Prefix every internal helper field with `__<macro_slug>_` and deselect only the dummy and internal fields before `MacroOutput`.

Because `AlteryxSelect` prunes `<SelectField>` entries that have `selected="True"` and no other attribute changes, **rename** any toggleable output field (or leave it `selected="False"`, or use `Dynamic Select` in `Formula` mode) so an `Action` tool (`UpdateValueFormula`) can reliably toggle its `@selected` attribute:

```xml
<Configuration>
  <OrderChanged value="False" />
  <CommaDecimal value="False" />
  <SelectFields>
    <SelectField field="__dummy_<macro_slug>" selected="False" />
    <SelectField field="__<macro_slug>_guard" selected="False" />
    <!-- Renamed so AlteryxSelect keeps this element in XML for Action tool updates -->
    <SelectField field="__<macro_slug>_status" selected="True" rename="StatusFlag" />
    <SelectField field="*Unknown" selected="True" />
  </SelectFields>
</Configuration>
```

## 5. Interface Structure (`<RuntimeProperties><Questions>`)

Organize parameters under a root `Tab` named `Parameters`, with separate top `Label` nodes for instructions and critical prerequisites, `LabelGroup` for required inputs, and collapsible `BooleanGroup` for optional settings:

```xml
<Questions>
  <Question>
    <Type>Tab</Type>
    <Description>Parameters</Description>
    <Name>Tab (10)</Name>
    <ToolId value="10" />
    <Questions>
      <Question>
        <Type>Label</Type>
        <Description>Describe what the macro does and how to configure its parameters.</Description>
        <Name>Label (11)</Name>
        <ToolId value="11" />
      </Question>
      <Question>
        <Type>Label</Type>
        <Description>Prerequisite: Enable "Cancel Running Workflow on Error" in the parent workflow Runtime settings.</Description>
        <Name>Label (12)</Name>
        <ToolId value="12" />
      </Question>
      <Question>
        <Type>LabelGroup</Type>
        <Description>Core Settings</Description>
        <Name>LabelGroup (13)</Name>
        <ToolId value="13" />
        <Questions>
          <!-- Required Question nodes -->
        </Questions>
      </Question>
      <Question>
        <Type>BooleanGroup</Type>
        <Description>Optional Settings</Description>
        <Name>Check Box (14)</Name>
        <ToolId value="14" />
        <Default value="False" />
        <Collapsable value="True" />
        <Questions>
          <!-- Optional Question nodes -->
        </Questions>
      </Question>
    </Questions>
  </Question>
</Questions>
```

Mark Question-to-Action / Question-to-tool connections and any connection that must route backward (`destination.x < origin.x`) with `Wireless="True"` so no visible wire ever goes backward:

```xml
<Connection name="#1" Wireless="True">
  <Origin ToolID="14" Connection="Question" />
  <Destination ToolID="15" Connection="Question" />
</Connection>
```

## 6. Metadata, Constants, and Embedded Macro Icon

```xml
<Properties>
  <Memory default="True" />
  <GlobalRecordLimit value="0" />
  <TempFiles default="True" />
  <Annotation on="True" includeToolName="False" />
  <ConvErrorLimit value="10" />
  <ConvErrorLimit_Stop value="False" />
  <CancelOnError value="True" />
  <DisableBrowse value="False" />
  <DisableAllOutput value="False" />
  <ShowAllMacroMessages value="False" />
  <ShowConnectionStatusIsOn value="True" />
  <ShowConnectionStatusOnlyWhenRunning value="True" />
  <ZoomLevel value="0" />
  <LayoutType>Horizontal</LayoutType>
  <Constants>
    <Constant>
      <Namespace>Question</Namespace>
      <Name>Check Box (14)</Name>
      <Value>False</Value>
      <IsNumeric value="False" />
    </Constant>
  </Constants>
  <MetaInfo>
    <NameIsFileName value="True" />
    <Name><!-- Macro Display Name --></Name>
    <Description><!-- Concise macro description --></Description>
    <RootToolName><!-- Macro Display Name --></RootToolName>
    <ToolVersion>1.0.0</ToolVersion>
    <ToolInDb value="False" />
    <CategoryName>Laboratory</CategoryName>
    <SearchTags><!-- keyword1, keyword2, keyword3 --></SearchTags>
    <Author><!-- Author Name --></Author>
    <Company><!-- Company Name --></Company>
    <Copyright><!-- YYYY Author / Company --></Copyright>
    <DescriptionLink actual="https://github.com/<owner>/<repo>" displayed="Alteryx <Name> Macro" />
  </MetaInfo>
  <RuntimeProperties>
    <Actions><!-- Action entries --></Actions>
    <Questions><!-- Parameters tab tree --></Questions>
    <ModuleType>Macro</ModuleType>
    <MacroCustomHelp value="True" />
    <MacroCustomHelpLink>https://github.com/<owner>/<repo></MacroCustomHelpLink>
    <MacroDynamicOutputFields value="True" />
    <MacroImage><!-- 171x171 base64 RGBA PNG (remove MacroImageStd if present) --></MacroImage>
  </RuntimeProperties>
</Properties>
```
