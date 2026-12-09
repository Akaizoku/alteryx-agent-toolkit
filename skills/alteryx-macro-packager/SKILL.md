---
name: alteryx-macro-packager
description: >-
  Package an Alteryx macro (.yxmc) locally as a distributable .yxi Tool
  Installer with a branded sample workflow, wired-up Open Example link,
  localized 02 Learn_one_tool_at_a_time samples, PSAYX build script, and
  automated .yxi archive verification.
---

# Alteryx Macro Packager Skill

Package an Alteryx macro (`.yxmc`) locally into a verified **`.yxi` Tool Installer** with a branded sample workflow, wired **Open Example** link, localized sample folders, `PSAYX` build script, and automated ZIP archive verification.

> [!NOTE]
> If the macro `.yxmc` itself still needs to be created, styled, or validated, run **`alteryx-macro-builder`** first.

## Required Companion Skills

Load and apply these companion skills alongside `alteryx-macro-packager`:

- **`/alteryx-macro-builder`**: Standalone `.yxmc` authoring, icon generation, schema hygiene, and engine validation.
- **`/alteryx-brand-guidelines`** *(bundled)*: Official Alteryx Brand Guidelines for the sample workflow and documentation copy.
- **`/alteryx-workflow-template`** *(bundled)*: Generate the branded banner (`BG_Image`), `TemplateImage`, and `8px`-grid stage containers for the sample workflow.
- **`/alteryx-designer`**: Validate the sample workflow locally with `AlteryxEngineCmd.exe` or `Invoke-AlteryxWorkflow.ps1 -Json`.

## Reference Map

| If the task involves… | Read / Use |
| :--- | :--- |
| Ready-to-use templates for `Resources/Build-YXI.ps1` and optional local `README.md` | [references/repo-templates.md](./references/repo-templates.md) |
| Automated `.yxi` ZIP archive verification (`config.xml`, root `icon.png`, versioned macro path & `<Example>` link, localized `02 Learn_one_tool_at_a_time` `Samples/`, leak check) | [scripts/Test-YxiPackage.ps1](./scripts/Test-YxiPackage.ps1) |

---

## Local Package Folder Layout

Organize the local packaging directory as follows:

```text
<macro-package-dir>/
├── Resources/
│   ├── Build-YXI.ps1
│   └── icon.png
├── Samples/
│   └── en/
│       └── 02 Learn_one_tool_at_a_time/
│           └── <CategoryName>/
│               └── <Name> Example Workflow.yxmd
├── <Macro Name>.yxmc
└── <Name>.yxi                        # Built locally by Resources/Build-YXI.ps1
```

---

## End-to-End Local Packaging Procedure

Execute these 4 phases in order when packaging a macro into a `.yxi` locally:

### Phase 1: Prepare Local Layout and Macro Assets

1. Create the local package directory tree (`Resources/`, `Samples/en/02 Learn_one_tool_at_a_time/<CategoryName>/`, where `<CategoryName>` matches the tool category, e.g., `Laboratory`).
2. Place the validated `<Macro Name>.yxmc` at the package root and its `1024×1024` 32-bit RGBA PNG source icon at `Resources/icon.png`.
3. Confirm `<MetaInfo>` in `<Macro Name>.yxmc` specifies `<ToolVersion>`, `<CategoryName>`, `<Author>`, and `<Description>`.
4. **Wire up the `Open Example` button in `<Macro Name>.yxmc`**: Alteryx Designer does not expose `<Example>` in the Workflow Configuration Meta Info UI, so add it directly in `<Macro Name>.yxmc` XML under `<Properties><MetaInfo>` (Designer preserves this element on save). Designer resolves `<Example><File>` relative to `%APPDATA%\Alteryx\Samples\<lang>\02 Learn_one_tool_at_a_time\`:

   ```xml
   <Example>
     <Description>Open Example</Description>
     <File><CategoryName>\<Name> Example Workflow.yxmd</File>
   </Example>
   ```

   For example, for a `Laboratory` macro named `My Macro`, set `<File>Laboratory\My Macro Example Workflow.yxmd</File>`.

### Phase 2: Create and Validate the Example Workflow (`Samples/en/02 Learn_one_tool_at_a_time/<CategoryName>/`)

Create `Samples/en/02 Learn_one_tool_at_a_time/<CategoryName>/<Name> Example Workflow.yxmd` so that once installed, the macro's tooltip/palette card shows the clickable **Open Example** link and the workflow also appears under **Help > Sample Workflows > Learn one tool at a time > `<CategoryName>`**:

1. Apply the same `/alteryx-workflow-template` banner (`BG_Image`), `TemplateImage`, `Inter` typography, and `8px`-grid stage containers as the macro.
2. Connect a minimal `Text Input` (1 sample row) into the macro, followed by a downstream tool (such as `Formula`) and a `Browse` tool.
3. Reference the installed versioned macro folder created by `PSAYX`:

   ```xml
   <EngineSettings Macro="<Name_With_Underscores>_<Major>_<Minor>_<Patch>\<Macro Name>.yxmc" />
   ```

   For example, for `Time Gate` version `1.0.0`, use `Time_Gate_1_0_0\Time Gate.yxmc`.

4. Add a borderless `TextBox` tip (`<Shape shape="3" />` / None) inside the macro stage container explaining how to test the macro and any required parent-workflow settings (such as `<CancelOnError value="True" />`). Always set `<Shape shape="3" />` (**None**) on every `TextBox` comment containing text, and enter a single whitespace character (`<Text><![CDATA[ ]]></Text>`) with `<Shape shape="3" />` on any empty spacer `TextBox` used solely to align containers.
5. **Validate locally**: Copy the example workflow to a scratch folder, temporarily point `Macro="..."` at the local `<Macro Name>.yxmc`, run `AlteryxEngineCmd.exe` (or `Invoke-AlteryxWorkflow.ps1 -Json`), confirm exit code `0`, and delete the scratch copy. Never leave a local relative path saved in `Samples/en/02 Learn_one_tool_at_a_time/<CategoryName>/<Name> Example Workflow.yxmd`.

### Phase 3: Build the `.yxi` Locally with `PSAYX` (`Resources/Build-YXI.ps1`)

Read [references/repo-templates.md](./references/repo-templates.md) and write `Resources/Build-YXI.ps1` using the [PSAYX PowerShell module](https://www.powershellgallery.com/packages/PSAYX):

1. Accept an optional `-Version` parameter (defaulting to the current semantic version, e.g., `"1.0.0"`).
2. Exclude `.git`, `Resources`, `YXI`, `LICENSE`, `*.bak`, `.git*`, `*.yxi`, and `*.md` from the staging folder.
3. Copy `Resources/icon.png` to the staging root as `icon.png`.
4. Duplicate `Samples/en` (containing `02 Learn_one_tool_at_a_time/<CategoryName>/<Name> Example Workflow.yxmd`) into all 8 additional Alteryx Designer locale folders (`de`, `es`, `fr`, `it`, `ja`, `pt`, `xx`, `zh`) if not already present. Keep `$CategoryName` aligned with `<MetaInfo><CategoryName>`, `<MetaInfo><Example><File>`, and the `Samples/en/02 Learn_one_tool_at_a_time/<CategoryName>/` folder.
5. Run `New-AlteryxPackage ... -Unattended`, remove the temporary `YXI` staging directory, and clean up any `.bak` files outside `.git`.

Run locally with PowerShell 7 (`pwsh`):

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File .\Resources\Build-YXI.ps1 -Version "1.0.0"
```

### Phase 4: Verify the Built `.yxi` Archive

Run [scripts/Test-YxiPackage.ps1](./scripts/Test-YxiPackage.ps1) to inspect the built `.yxi` as a ZIP archive:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<skill-dir>/scripts/Test-YxiPackage.ps1" `
  -YxiPath ".\<Name>.yxi" `
  -ExpectedName "<Name>" `
  -ExpectedVersion "1.0.0" `
  -ExpectedCategory "Laboratory" `
  -ExpectedMacroFile "<Macro Name>.yxmc"
```

Confirm all 5 checks pass:

- `config.xml` contains the expected `<Name>`, `<CategoryName>`, `<ToolVersion>`, `<Author>`, `<Description>`, and `<Icon>icon.png</Icon>`.
- `icon.png` is present at the archive root.
- `<Name_With_Underscores>_<Major>_<Minor>_<Patch>/<Macro Name>.yxmc` is present, its `<Properties><MetaInfo><Example>` specifies `<Description>` and `<File><CategoryName>\<Name> Example Workflow.yxmd</File>`, and the versioned macro path matches `<EngineSettings Macro="..." />` inside the example workflow.
- Localized `Samples/{de,en,es,fr,it,ja,pt,xx,zh}/02 Learn_one_tool_at_a_time/<CategoryName>/<Name> Example Workflow.yxmd` entries are present and match `<Example><File>` in the `.yxmc`.
- Zero `.github`, `.git`, `.md`, `.bak`, or `Resources/` files leaked into the archive.
