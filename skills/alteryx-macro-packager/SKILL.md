---
name: alteryx-macro-packager
description: >-
  Create the canonical GitHub repository structure, sample workflow, PSAYX
  build script, documentation, and GitHub Release workflow to package an
  Alteryx macro (.yxmc) as a distributable .yxi Tool Installer. Use when
  turning a standalone .yxmc macro into a documented, release-ready repository
  with a wired-up Open Example link, localized 02 Learn_one_tool_at_a_time
  samples, and automated .yxi archive verification.
---

# Alteryx Macro Packager Skill

Scaffold and verify a complete GitHub repository around an Alteryx macro (`.yxmc`) to distribute it as a **`.yxi` Tool Installer** with a branded sample workflow, `PSAYX` build script, repository hygiene files, comprehensive `README.md` documentation, and automated GitHub Releases on version tags.

> [!NOTE]
> If the macro `.yxmc` itself still needs to be created, styled, or validated, run **`alteryx-macro-builder`** first.

## Required Companion Skills

Load and apply these companion skills alongside `alteryx-macro-packager`:

- **`/alteryx-macro-builder`** — Standalone `.yxmc` authoring, icon generation, schema hygiene, and engine validation.
- **`/alteryx-brand-guidelines`** *(bundled)* — Official Alteryx Brand Guidelines for the sample workflow and documentation copy.
- **`/alteryx-workflow-template`** *(bundled)* — Generate the branded banner (`BG_Image`), `TemplateImage`, and `8px`-grid stage containers for the sample workflow.
- **`/alteryx-designer`** — Validate the sample workflow locally with `AlteryxEngineCmd.exe` or `Invoke-AlteryxWorkflow.ps1 -Json`.

## Reference Map

| If the task involves… | Read / Use |
| :--- | :--- |
| Ready-to-use templates for `Resources/Build-YXI.ps1`, `.github/workflows/release.yml`, `.gitattributes`, `.gitignore`, `LICENSE`, and `README.md` | [references/repo-templates.md](./references/repo-templates.md) |
| Automated `.yxi` ZIP archive verification (`config.xml`, root `icon.png`, versioned macro path & `<Example>` link, localized `02 Learn_one_tool_at_a_time` `Samples/`, leak check) | [scripts/Test-YxiPackage.ps1](./scripts/Test-YxiPackage.ps1) |

---

## Canonical Repository Layout

Organize the repository as follows:

```text
alteryx-<macro-slug>/
├── .github/
│   └── workflows/
│       └── release.yml
├── Resources/
│   ├── Build-YXI.ps1
│   ├── icon.png
│   ├── Macro.png
│   ├── Installation.png
│   ├── Configuration.png
│   └── Example.png
├── Samples/
│   └── en/
│       └── 02 Learn_one_tool_at_a_time/
│           └── <CategoryName>/
│               └── <Name> Example Workflow.yxmd
├── .gitattributes
├── .gitignore
├── LICENSE
├── README.md
└── <Macro Name>.yxmc
```

> [!NOTE]
> Built `.yxi` files are git-ignored (`.gitignore`) and published as GitHub Release assets rather than committed to source control.

---

## End-to-End Packaging Procedure

Execute these 6 phases in order when packaging a macro into a `.yxi` repository:

### Phase 1: Initialize Repository Layout and Macro Assets

1. Create the canonical directory tree (`alteryx-<macro-slug>/`, `.github/workflows/`, `Resources/`, `Samples/en/02 Learn_one_tool_at_a_time/<CategoryName>/`, where `<CategoryName>` matches the tool category, e.g., `Laboratory`).
2. Place the validated `<Macro Name>.yxmc` at the repository root and its `1024×1024` 32-bit RGBA PNG source icon at `Resources/icon.png`.
3. Confirm `<MetaInfo>` in `<Macro Name>.yxmc` matches the target repository URL (`<DescriptionLink>` and `<MacroCustomHelpLink>`), `<ToolVersion>`, `<CategoryName>`, and `<Author>`.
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
5. **Validate locally**: Copy the example workflow to a scratch folder, temporarily point `Macro="..."` at the local `<Macro Name>.yxmc`, run `AlteryxEngineCmd.exe` (or `Invoke-AlteryxWorkflow.ps1 -Json`), confirm exit code `0`, and delete the scratch copy. Never leave a local relative path committed in `Samples/en/02 Learn_one_tool_at_a_time/<CategoryName>/<Name> Example Workflow.yxmd`.

### Phase 3: Add the `PSAYX` Build Script (`Resources/Build-YXI.ps1`)

Read [references/repo-templates.md](./references/repo-templates.md) and write `Resources/Build-YXI.ps1` using the [PSAYX PowerShell module](https://www.powershellgallery.com/packages/PSAYX):

1. Accept an optional `-Version` parameter (defaulting to the current semantic version, e.g., `"1.0.0"`) so local builds and CI tag builds share one script.
2. Exclude `.git`, `Resources`, `YXI`, `LICENSE`, `*.bak`, `.git*`, `*.yxi`, and `*.md` from the staging folder.
3. Copy `Resources/icon.png` to the staging root as `icon.png`.
4. Duplicate `Samples/en` (containing `02 Learn_one_tool_at_a_time/<CategoryName>/<Name> Example Workflow.yxmd`) into all 8 additional Alteryx Designer locale folders (`de`, `es`, `fr`, `it`, `ja`, `pt`, `xx`, `zh`) if not already present. Keep `$CategoryName` aligned with `<MetaInfo><CategoryName>`, `<MetaInfo><Example><File>`, and the `Samples/en/02 Learn_one_tool_at_a_time/<CategoryName>/` folder.
5. Run `New-AlteryxPackage ... -Unattended`, remove the temporary `YXI` staging directory, and clean up any `.bak` files outside `.git`.

Run locally with PowerShell 7 (`pwsh`):

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File .\Resources\Build-YXI.ps1 -Version "1.0.0"
```

### Phase 4: Add Repository Hygiene and Documentation

Read [references/repo-templates.md](./references/repo-templates.md) for the exact templates:

1. **`.gitattributes`**: Enable `* text=auto` LF normalization.
2. **`.gitignore`**: Ignore `*.bak`, `**/Output/`, and `*.yxi`.
3. **`LICENSE`**: Standard MIT License with current year and author.
4. **`README.md`**: Include all 6 required sections:
   - Title, one-paragraph overview, and `![Macro Process](Resources/Macro.png)`.
   - Table of Contents (`## Table of Contents <!-- omit in toc -->`).
   - **Installation** (`.yxi` download/install instructions, Designer tool category, `![Macro Installation](Resources/Installation.png)`).
   - **Usage > Configuration** (inputs, parent-workflow prerequisites, every parameter under `Parameters`, and `![Macro Configuration](Resources/Configuration.png)`).
   - **Usage > Example** (clicking **Open Example** on the macro's tool palette card or opening **Help > Sample Workflows > Learn one tool at a time > `<CategoryName>` > `<Name> Example Workflow`**, plus `![Macro Example](Resources/Example.png)`).
   - **Dependencies** (runtime dependencies if any, plus `PSAYX` for rebuilding the `.yxi`).
5. **Screenshots**: Note which `Resources/` screenshots (`Macro.png`, `Installation.png`, `Configuration.png`, `Example.png`) are present or need to be captured from Alteryx Designer Desktop before release.

### Phase 5: Configure Automated GitHub Releases (`.github/workflows/release.yml`)

Copy the workflow template from [references/repo-templates.md](./references/repo-templates.md) into `.github/workflows/release.yml`:

- Triggers on `push` to `v*` tags with `contents: write` permissions.
- Runs on `windows-latest` with `pwsh`, installs `PSAYX` from `PSGallery`, strips the leading `v` from `${{ github.ref_name }}`, and calls `.\Resources\Build-YXI.ps1 -Version $version`.
- Checks `gh release view $tag` before creating so the workflow succeeds both for CLI tag pushes (`git tag v1.0.0 && git push origin v1.0.0`) and for tags created via the GitHub **Releases > Draft a new release** UI.

### Phase 6: Verify the Built `.yxi` Archive

Before publishing a release, build the `.yxi` locally (if `pwsh` and `PSAYX` are installed) and run [scripts/Test-YxiPackage.ps1](./scripts/Test-YxiPackage.ps1) to inspect the `.yxi` as a ZIP archive:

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
