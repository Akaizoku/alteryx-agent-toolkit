---
name: alteryx-macro-builder
description: >-
  Build, configure, and validate a standalone production-ready Alteryx Designer
  Desktop macro (.yxmc). Use when creating or refactoring a single .yxmc file
  with Alteryx Brand Guidelines canvas styling, a custom embedded macro icon,
  schema-agnostic pass-through hygiene, a clean Parameters interface, complete
  metadata, and end-to-end AlteryxEngineCmd.exe verification.
---

# Alteryx Macro Builder Skill

Build, configure, and validate a standalone, production-ready **Alteryx Designer Desktop macro (`.yxmc`)** from scratch or from an existing draft, following Alteryx Brand Guidelines, schema-agnostic pass-through hygiene, clean interface design, and automated engine verification.

> [!NOTE]
> This skill produces a single standalone `.yxmc` file (plus an optional `Resources/icon.png` source asset). To scaffold a full GitHub repository, sample workflow, `.yxi` installer build script, README, and GitHub Release workflow around the macro, use the **`alteryx-macro-packager`** skill next.

## Required Companion Skills

Load and apply these companion skills alongside `alteryx-macro-builder`:

- **`/alteryx-brand-guidelines`** *(bundled)* — Official Alteryx Brand Guidelines (`Snow`, `Dove`, `Slate`, `Ocean`, `45° Sunrise` gradient, `Inter` typography, and CODE tone of voice).
- **`/alteryx-workflow-template`** *(bundled)* — Generate the base header banner (`BG_Image`) and `8px`-grid stage layout (`New-AlteryxWorkflowTemplate.ps1`).
- **`/alteryx-designer`** — Inspect local Designer sample XML (`Find-DesignerSampleWorkflows.ps1`), author native tools, and execute/validate workflows via `Invoke-AlteryxWorkflow.ps1 -Json` or `AlteryxEngineCmd.exe`.

## Reference Map

| If the task involves… | Read / Use |
| :--- | :--- |
| Concrete XML patterns for `MacroInput`, `MacroOutput`, `AlteryxSelect` + `Action` workarounds, `<Questions>`, `<Constants>`, `<MetaInfo>`, and canvas icon `TextBox` | [references/xml-and-interface-patterns.md](./references/xml-and-interface-patterns.md) |
| Rendering a `1024×1024` yellow-circle RGBA icon, downscaling to `171×171` (`<MacroImage>`) and `256×256` (canvas `BG_Image`), or embedding icons into a `.yxmc` | [scripts/New-MacroIcon.ps1](./scripts/New-MacroIcon.ps1) |

---

## End-to-End Build Procedure

Execute these 6 phases in order when building or refactoring a standalone `.yxmc`:

### Phase 1: Canvas Layout and Visual Template

Follow **Alteryx Brand Guidelines** (via `/alteryx-workflow-template`):

1. **Grid**: Align coordinates and widths to `8px` multiples on a `1200px` 12-column canvas starting at `x="56"`.
2. **Colors**:
   - Canvas and title/description backgrounds: `Snow` (`#FFFFFF`).
   - Banner (`Node 1`): `1920×96` `BG_Image` placed at `x="56" y="54" width="1200" height="60"`.
   - Stage `ToolContainer`s: `FillColor="#F0F0F0"` (`Dove`), `TextColor="#1E1E1E"` (`Slate`), `BorderColor="#1E1E1E"`, `Transparency="25"`, `Margin="24"`.
   - Never use legacy pre-2026 colors (`#00263E`, `#AA9767`, `#314C4A`, `#ECF2F2`).
3. **Typography**: `Inter` (`24pt` Bold for Title, `9.75pt` Regular for Description).
4. **Canvas Icon**: Place the macro's custom icon to the left of the title and description:
   - Add a borderless `TextBox` (`Shape="3"`, `FillColor="White"`) at `x="56" y="126" width="72" height="72"` with a `256×256` RGBA PNG embedded in `<BG_Image>`.
   - Shift the Title (`Node 2`) and Description (`Node 3`) to `x="144" width="1112"` so their right edge aligns with the `1200px` banner (`56 + 1200 = 144 + 1112 = 1256`).
5. **Standard Stage Containers**:
   - `Interface` (top row across the canvas)
   - `Data input` (left)
   - `Data processing` (center)
   - `Data output` (right)
   - Leave at least **2 grid spaces (`24px` on Alteryx's `12px` grid)** of empty space between adjacent container outer borders (both horizontally between stage containers and vertically between `Interface` and the data stage containers, accounting for `Margin="24"` around `<ChildNodes>`) so containers never overlap.
6. **Comment `TextBox` & Container-Alignment Spacer Rules**:
   - Always set `<Shape shape="3" />` (**None**) on every `TextBox` comment that contains text (Title, Description, stage notes, or inline tips).
   - When using an empty `TextBox` solely to align or size `ToolContainer`s, always set `<Shape shape="3" />` (**None**), `width="12" height="12"`, and enter a **single whitespace character** (`<Text><![CDATA[ ]]></Text>`) as its value to avoid issues with empty comment text in Alteryx Designer.

### Phase 2: Custom Icon Generation and Embedding

When no custom icon is provided, generate one matching the shared macro visual language (or resize and embed a supplied PNG using [scripts/New-MacroIcon.ps1](./scripts/New-MacroIcon.ps1)):

1. **Format**: `1024×1024` 32-bit RGBA PNG (`Format32bppArgb`) saved to `Resources/icon.png` (or alongside the `.yxmc` when working standalone).
2. **Background**: 100% transparent outside the circle.
3. **Circle**: Solid yellow `#ffcd50` (`RGB(255, 205, 80)`), anti-aliased, filling the canvas with a `4px` margin.
4. **Glyph**: Simple white (`#FFFFFF`) geometric line-art representing the macro's function, centered inside the circle with ~`4%` stroke weight (`40px`–`44px` on a `1024px` canvas) so it remains legible at `32×32` on the Designer canvas.
5. **Rendering on Windows**: Use `.NET` `System.Drawing` in PowerShell with `SmoothingMode::AntiAlias`, `PixelOffsetMode::HighQuality`, and `CompositingQuality::HighQuality`.
6. **Embedding in `.yxmc`**:
   - Downscale `icon.png` to `171×171` RGBA PNG using `InterpolationMode::HighQualityBicubic` and base64-encode into `<Properties><RuntimeProperties><MacroImage>`.
   - Remove `<MacroImageStd ... />` if present.
   - Downscale `icon.png` to `256×256` RGBA PNG and base64-encode into the canvas icon `TextBox`'s `<BG_Image>` element.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<skill-dir>/scripts/New-MacroIcon.ps1" `
  -SourcePng ".\Resources\icon.png" `
  -MacroPath ".\<Macro Name>.yxmc" `
  -CanvasIconNodeId 4
```

### Phase 3: Macro Input, Output, and Schema Hygiene

Read [references/xml-and-interface-patterns.md](./references/xml-and-interface-patterns.md) for exact XML snippets. Apply these rules so pass-through and utility macros never interfere with upstream user schemas:

1. **Dummy Text Input Naming**:
   - In `MacroInput` (`<UseFileInput value="False" />`), include **1 row** and **1 field** named `__dummy_<macro_slug>` (for example, `__dummy_time_gate`) with a benign non-empty string value (`placeholder`).
   - Set `<ShowFieldMap value="False" />` and `<MacroDynamicOutputFields value="True" />`.
   - Set `<Optional value="True" />` when the macro can run standalone without an upstream connection.
2. **Anchor Abbreviations**:
   - For macros with a single input and single output, leave anchor abbreviations empty (`<Abbrev />`).
3. **Namespace All Internal Helper Fields**:
   - Prefix every temporary or internal field created inside the macro with `__<macro_slug>_` (for example, `__time_gate_guard`, `__time_gate_outside_hours`).
   - Never use generic internal names like `GuardCheck`, `Status`, or `StartHour` that could collide with user columns and cause downstream `Select` tools to drop user data.
4. **Schema-Agnostic Pass-Through**:
   - Pass all upstream user columns through via `<SelectField field="*Unknown" selected="True" />`.
   - Explicitly deselect only `__dummy_<macro_slug>` and `__<macro_slug>_*` helper fields before `MacroOutput`.
   - If the macro has an optional input and deselects `__dummy_<macro_slug>`, ensure at least one output field (such as a renamed status field) is enabled by default so standalone runs do not fail with `No fields were selected`.

### Phase 4: Interface Design (`<RuntimeProperties><Questions>`)

1. **Tab Name**: Rename the root `Tab` description to `Parameters`.
2. **Top Instruction Labels**:
   - Place a `Label` at the top of `Parameters` describing what the macro does and how to configure it.
   - Add any critical prerequisite (such as enabling `Cancel Running Workflow on Error` in the parent workflow's Runtime settings) as a **separate `Label` node** directly below so it renders on its own line.
3. **Grouping and Collapsible Options**:
   - Group related required parameters inside a `LabelGroup` with a clear caption (for example, `Business Hours`).
   - Place optional parameters inside a collapsible `BooleanGroup` (`<Collapsable value="True" />`) with a sensible `<Default>`.
4. **Clean Wiring, Spacing, and Constants**:
   - Separate **Interface tools** (`Questions.*`, `Action`, `Condition`, `ErrorMessage`) by a **minimum of 9 grid spaces (`108px` clear gap → `>= 168px` / `14`-grid-space pitch on Alteryx's `12px` grid)** so question labels and action annotations never overlap (and separate standard workflow tools by at least 5 grid spaces / `120px` pitch).
   - Mark Question-to-tool connections and any connection that must go backward (`destination.x < origin.x`) with `Wireless="True"` so no visible wire ever runs backward and the canvas stays tidy.
   - Keep each Question node's `<Configuration>` synchronized with its `<RuntimeProperties><Questions>` entry.
   - Populate `<Properties><Constants>` with default `<Value>` entries so standalone macro execution uses the intended defaults.
5. **Select + Action Tool Caveat**:
   - `AlteryxSelect` prunes `<SelectField>` elements from XML when a field is `selected="True"` with no other modifications, causing the field to vanish from an `Action` tool's `Update Value` tree.
   - To keep a default-selected field updatable by a `Check Box` + `Action` (`UpdateValueFormula`), use one of these three patterns:
     - **Rename** it to a business-friendly output name (for example, `rename="IsOutsideBusinessHours"`),
     - Leave it `selected="False"` in `Select`, or
     - Use `Dynamic Select` (`Mode="Formula"`).

### Phase 5: Metadata and Runtime Properties

Configure `<Properties>` and `<MetaInfo>`:

- `<DisableBrowse value="False" />` and `<DisableAllOutput value="False" />`.
- `<CancelOnError value="True" />` when the macro relies on `Message` (`ErrorStop`) to halt execution.
- `<MetaInfo>`:
  - `<NameIsFileName value="True" />`
  - `<Name>` and `<RootToolName>`: Macro display name
  - `<ToolVersion>`: Semantic version (`1.0.0`)
  - `<CategoryName>`: Target Designer palette (for example, `Laboratory`)
  - `<SearchTags>`: Comma-separated keywords
  - `<Author>`, `<Company>`, `<Copyright>`
  - `<DescriptionLink actual="https://github.com/<owner>/<repo>" displayed="Alteryx <Name> Macro" />`
- `<RuntimeProperties>`:
  - `<MacroCustomHelp value="True" />`
  - `<MacroCustomHelpLink>https://github.com/<owner>/<repo></MacroCustomHelpLink>`

### Phase 6: Validation with `AlteryxEngineCmd.exe`

Never declare completion on XML edits alone. Run end-to-end tests with `AlteryxEngineCmd.exe` (or `Invoke-AlteryxWorkflow.ps1 -Json` from `/alteryx-designer`):

1. **Standalone Run**: Execute `<Macro Name>.yxmc` directly and verify exit code `0` with `0` warnings and `1` output record.
2. **Happy Path and Optional Toggles**: Run scratch `.yxmd` workflows that call the local `.yxmc` with each checkbox/toggle combination (`True` and `False`) and inspect the written CSV output columns.
3. **Error / Edge Branches**: Trigger any stop-error or validation paths (both default and custom message modes) and verify the exact engine diagnostic message and exit code.
4. **Schema Collision Test**: Pass upstream columns with common names (including any parameter names or generic names like `Status`, `StartHour`, `GuardCheck`) through the macro and confirm every user column exits untouched with no leaked `__dummy_*` or `__<macro_slug>_*` columns.
5. **Cleanup**: Remove temporary scratch test workflows and outputs after all 4 verification gates pass.
