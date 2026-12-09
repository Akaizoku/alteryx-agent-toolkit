# Alteryx Agent Toolkit

**Alteryx Agent Toolkit** is a companion plugin and skill suite for the official **[Alteryx plugin & skills (`alteryx/skills`)](https://github.com/alteryx/skills)** and the **Alteryx MCP server** (both the hosted Alteryx One MCP gateway and the local Alteryx Designer `alteryx-mcp-server`). It builds on and directly leverages the official Alteryx skills and MCP toolsets to equip AI agents to author complete, executive-ready, **100% portable Alteryx demonstration suites** (from a customer briefing dossier `context.md`, prompt context, or a generic domain/use-case brief), build and package standalone **`.yxmc` macros** and custom **Platform SDK v2 tools** as verified **`.yxi` Tool Installers**, generate branded **`.yxtd` workflow templates**, and apply official **Alteryx Brand Guidelines**.

> **Companion Relationship:** This repository does **not** replace the official Alteryx plugin or MCP server. Instead, it is designed to run alongside them — leveraging official skills (`alteryx-designer`, `alteryx-asset-discovery`, `alteryx-insights`) and MCP workflow/asset/insights toolsets for core Alteryx interaction, execution, and validation while adding specialized playbooks, brand standards, packaging pipelines, and automation scripts on top.

Packaged for **Antigravity**, **Codex**, **Claude Code / Desktop**, **OpenCode**, **Mistral Vibe Desktop**, and generic Agent Skills tools.

## Table of Contents <!-- omit in toc -->

1. [Official Alteryx Companion Plugin & MCP Server](#official-alteryx-companion-plugin--mcp-server)
2. [Included Components](#included-components)
   1. [Skills](#skills)
   2. [Reference Guides](#reference-guides)
   3. [Helper Scripts](#helper-scripts)
3. [Installation](#installation)
   1. [Antigravity](#antigravity)
   2. [Codex](#codex)
   3. [Claude Code](#claude-code)
   4. [Claude Desktop](#claude-desktop)
   5. [OpenCode](#opencode)
   6. [Mistral Vibe Desktop](#mistral-vibe-desktop)
   7. [Skills Only (Cursor, Gemini CLI, etc.)](#skills-only-cursor-gemini-cli-etc)
4. [Example Prompts](#example-prompts)
5. [Repository Structure](#repository-structure)

## Official Alteryx Companion Plugin & MCP Server

**Alteryx Agent Toolkit** is built as a **companion** to the official **[Alteryx skills/plugin (`alteryx/skills`)](https://github.com/alteryx/skills)** and the **Alteryx MCP server**. Install and connect the official Alteryx plugin alongside this toolkit so agents can leverage its skills and toolsets end-to-end:

- **Official Alteryx Skills & Plugin ([`alteryx/skills`](https://github.com/alteryx/skills)):**
  - `alteryx-designer` — Leveraged by `alteryx-demo-builder`, `alteryx-macro-builder`, `alteryx-macro-packager`, and `alteryx-sdk-builder` for workflow authoring, MCP workflow tool operations, local Designer sample inspection (`Find-DesignerSampleWorkflows.ps1`), and local engine execution/validation (`Invoke-AlteryxWorkflow.ps1` / `AlteryxEngineCmd.exe`).
  - `alteryx-asset-discovery` — Leveraged to discover and verify existing governed workflows, macros, and dataset schemas in Alteryx One before building or extending solutions.
  - `alteryx-insights` — Leveraged to query governed datasets and generate Auto Insights analyses alongside generated demo suites and workflows.
- **Alteryx MCP Server:**
  - **Alteryx One MCP gateway (`alteryx`)** — Provides OAuth-authenticated MCP toolsets for governed asset discovery, workflow creation/execution, and Auto Insights in Alteryx One.
  - **Local Alteryx Designer MCP server (`alteryx-mcp-server` / `alteryx-local`, Designer 2026.2+)** — Provides local MCP workflow authoring, editing, and execution toolsets on Windows machines with Alteryx Designer installed.
- **Recommended Companion `.yxi` Tools (leveraged automatically by `alteryx-demo-builder` when installed):**
  - **[HTML Report (`alteryx-html-report`)](https://github.com/Akaizoku/alteryx-html-report)** — Generates interactive, offline-safe HTML5 executive reports from a single tool (`Custom HTML Template` or `Built-in` mode).
  - **[ECB Euro FX Reference Rates (`alteryx-ecb-fx-rates`)](https://github.com/Akaizoku/alteryx-ecb-fx-rates)** — Fetches live/historical European Central Bank FX rates when `EUR` is the reference currency.
  - **[BoE Spot Rates (`alteryx-boe-fx-rates`)](https://github.com/Akaizoku/alteryx-boe-fx-rates)** — Fetches live/historical Bank of England spot FX rates when `GBP` is the reference currency.

*(Note: `alteryx-brand-guidelines` and `alteryx-workflow-template` are already bundled in this toolkit.)*

## Included Components

| Component | Name | Description |
| :--- | :--- | :--- |
| **Skill** | `alteryx-demo-builder` | Master `SKILL.md` playbook enforcing the canonical directory structure, Alteryx Brand styling, native + approved custom `.yxi` XML standards (`HTMLReport`, ECB/BoE FX), IE11-safe Explorer Box UI, HTML5 report UX, and 4-gate pre-delivery verification |
| **Skill** | `alteryx-macro-builder` | Build, configure, and validate a standalone production-ready Alteryx Designer Desktop macro (`.yxmc`) with Alteryx Brand layout, custom embedded icon, schema hygiene, and `AlteryxEngineCmd.exe` verification |
| **Skill** | `alteryx-macro-packager` | Create the canonical GitHub repository structure, branded sample workflow, `PSAYX` `.yxi` build script, documentation, GitHub Release workflow, and `.yxi` archive verification |
| **Skill** | `alteryx-sdk-builder` | Build, style, test, and package custom Alteryx Platform SDK v2 tools (Python SDK v2 + React UI SDK) as lean, pruned, engine-verified `.yxi` Tool Installers |
| **Skill** | `alteryx-brand-guidelines` | Official Alteryx Brand Guidelines covering the color palette, Sunrise gradient, logo usage, typography, illustration, photography, 8px/12-column grid, and CODE brand voice/messaging |
| **Skill** | `alteryx-workflow-template` | Generate and customize Alteryx Designer Desktop workflow templates (`.yxtd`) with embedded base64 PNG header banners (`BG_Image`), gallery thumbnails (`TemplateImage`), and 8px-grid stage `ToolContainer`s |
| **References** | `references/*.md` | Modular technical specifications covering demo canvas XML, Explorer Box & HTML5 reports, A4 PDF one-pagers, data/documentation/AI deliverables, macro XML & interface patterns, macro repo templates, official brand rules, and `.yxtd` schema |
| **Scripts** | `scripts/*` | Reusable PowerShell and Python scripts for demo setup/auditing, macro icon rendering/embedding, `.yxi` package verification, and `.yxtd` workflow template generation |

### Skills

- `alteryx-demo-builder` ([`skills/alteryx-demo-builder/SKILL.md`](skills/alteryx-demo-builder/SKILL.md)) — Guides agents end-to-end across 9 phases from `context.md`, prompt-provided customer context, or a generic domain/use-case brief (no customer name or logo required) through workflow execution, A4 PDF one-pager generation, and automated verification.
- `alteryx-macro-builder` ([`skills/alteryx-macro-builder/SKILL.md`](skills/alteryx-macro-builder/SKILL.md)) — Guides agents across 6 phases to build, style, configure, and engine-validate a single standalone `.yxmc` macro.
- `alteryx-macro-packager` ([`skills/alteryx-macro-packager/SKILL.md`](skills/alteryx-macro-packager/SKILL.md)) — Guides agents across 6 phases to scaffold a macro GitHub repository, sample workflow, `PSAYX` build script, `README.md`, GitHub Release workflow, and `.yxi` archive verification.
- `alteryx-sdk-builder` ([`skills/alteryx-sdk-builder/SKILL.md`](skills/alteryx-sdk-builder/SKILL.md)) — Guides agents across 6 phases to build, brand, unit-test, prune, package, and `AlteryxEngineCmd.exe`-verify custom Alteryx Platform SDK v2 (Python SDK v2 + React UI SDK) tools as `.yxi` installers.
- `alteryx-brand-guidelines` ([`skills/alteryx-brand-guidelines/SKILL.md`](skills/alteryx-brand-guidelines/SKILL.md)) — Applies official Alteryx Brand Guidelines across visual and written assets.
- `alteryx-workflow-template` ([`skills/alteryx-workflow-template/SKILL.md`](skills/alteryx-workflow-template/SKILL.md)) — Generates brand-compliant `.yxtd` workflow templates with pixel-accurate `BG_Image` and `TemplateImage` base64 PNGs.

### Reference Guides

Located in [`skills/alteryx-demo-builder/references/`](skills/alteryx-demo-builder/references/):

- [`canvas-and-xml-standards.md`](skills/alteryx-demo-builder/references/canvas-and-xml-standards.md) — Exact `1200px` header stack coordinates, `y="557"` top-aligned stage containers, `120px` tool spacing, named multi-input wires, `Wireless="True"`, `Message` exception warnings, `<MetaInfo>`, Excel range overwrite, and native HTML5 report Alteryx pipeline.
- [`explorer-box-and-html-reports.md`](skills/alteryx-demo-builder/references/explorer-box-and-html-reports.md) — IE11/Trident layout and `fitToBox()` zoom lock for `overview.html` (`1200×1092`) and `summary.html` (`1200×336`), `alteryx-chrome:` protocol resolution, and offline-safe interactive HTML5 executive report UX standards.
- [`one-pager-pdf-generation.md`](skills/alteryx-demo-builder/references/one-pager-pdf-generation.md) — Automated single-page A4 portrait (`210mm × 297mm`) PDF one-pager workflow: headless Chrome output screenshots, inline `.yxmd` vector SVG diagrams, Alteryx Brand layout, single-page PDF printing, and `794×1123` PNG visual verification.
- [`documentation-and-ai-deliverables.md`](skills/alteryx-demo-builder/references/documentation-and-ai-deliverables.md) — Deterministic Python dummy data (`uv run --with openpyxl`), `Reset-DemoEnvironment.ps1`, AI-ready CSVs, non-expert `README.md` with Mermaid flows and domain-only glossary, and `demo.md` (Great Demo! configuration & live presenter script).
- [`verification-checklist.md`](skills/alteryx-demo-builder/references/verification-checklist.md) — Four-gate pre-delivery audit checklist (Brand/XML, Alteryx Engine execution, Output integrity, and Portability & Links).

Located in [`skills/alteryx-macro-builder/references/`](skills/alteryx-macro-builder/references/):

- [`xml-and-interface-patterns.md`](skills/alteryx-macro-builder/references/xml-and-interface-patterns.md) — Concrete XML snippets for the `1200px` header stack + canvas icon `TextBox`, schema-agnostic `MacroInput`/`MacroOutput`, `AlteryxSelect` + `Action` caveat workarounds, `<Questions>`, `<Constants>`, and `<MetaInfo>`.

Located in [`skills/alteryx-macro-packager/references/`](skills/alteryx-macro-packager/references/):

- [`repo-templates.md`](skills/alteryx-macro-packager/references/repo-templates.md) — Ready-to-use templates for `Resources/Build-YXI.ps1`, `.github/workflows/release.yml`, `.gitattributes`, `.gitignore`, MIT `LICENSE`, and `README.md`.

Located in [`skills/alteryx-sdk-builder/references/`](skills/alteryx-sdk-builder/references/):

- [`sdk-pitfalls.md`](skills/alteryx-sdk-builder/references/sdk-pitfalls.md) — Compact reference covering deferred connected metadata push (`0xC0000005` prevention), defensive `AMPEnvironmentV2` access, portable path sanitization, `SdkToolTestService` caveats, `02 Learn_one_tool_at_a_time` `<Example>` paths, `ayx_plugin_cli` cache hygiene, anchored `^Resources` leak checks, and safe `site-packages` pruning.
- [`repo-templates.md`](skills/alteryx-sdk-builder/references/repo-templates.md) — Parameterized templates for `ayx_workspace.json`, `backend/setup.py`, `Resources/Build-YXI.ps1`, `Resources/Test-YXI.ps1`, `.github/workflows/release.yml`, `.gitattributes`, `.gitignore`, MIT `LICENSE`, and `README.md`.

Located in [`skills/alteryx-brand-guidelines/references/`](skills/alteryx-brand-guidelines/references/):

- [`colors.md`](skills/alteryx-brand-guidelines/references/colors.md), [`logo.md`](skills/alteryx-brand-guidelines/references/logo.md), [`typography.md`](skills/alteryx-brand-guidelines/references/typography.md), [`illustration.md`](skills/alteryx-brand-guidelines/references/illustration.md), [`photography.md`](skills/alteryx-brand-guidelines/references/photography.md), [`grid.md`](skills/alteryx-brand-guidelines/references/grid.md), and [`voice-and-messaging.md`](skills/alteryx-brand-guidelines/references/voice-and-messaging.md) — Detailed specifications for the official Alteryx Brand Guidelines.

Located in [`skills/alteryx-workflow-template/references/`](skills/alteryx-workflow-template/references/):

- [`brand-styling.md`](skills/alteryx-workflow-template/references/brand-styling.md) — Alteryx Brand Guidelines mapping for `.yxtd` banners, typography, shapes, and stage containers.
- [`yxtd-schema.md`](skills/alteryx-workflow-template/references/yxtd-schema.md) — `.yxtd` XML schema, 8px modular coordinates, `<MetaInfo>`, and `<Template>` reference.

### Helper Scripts

Located in [`skills/alteryx-demo-builder/scripts/`](skills/alteryx-demo-builder/scripts/):

- [`Build-OpenInChrome.ps1`](skills/alteryx-demo-builder/scripts/Build-OpenInChrome.ps1) — Compiles the zero-flash C# `WindowsApplication` `OpenInChrome.exe` launcher for `alteryx-chrome:` URIs.
- [`Register-AlteryxChromeProtocol.ps1`](skills/alteryx-demo-builder/scripts/Register-AlteryxChromeProtocol.ps1) — Per-user `HKCU` registration and `-Uninstall` script (no admin rights required).
- [`Set-DemoJunction.ps1`](skills/alteryx-demo-builder/scripts/Set-DemoJunction.ps1) — Optional user-run script that creates or updates the `C:\demo` NTFS directory junction targeting the demo repository, runs `attrib +S C:\demo /L` on the junction link itself, assigns the `%SystemRoot%\System32\SHELL32.dll,207` folder icon via `desktop.ini`, and pins `C:\demo` to File Explorer Quick Access.
- [`Setup-DemoEnvironment.ps1`](skills/alteryx-demo-builder/scripts/Setup-DemoEnvironment.ps1) — Optional manual demo setup script that registers `alteryx-chrome:` and configures the `C:\demo` NTFS junction (`attrib +S C:\demo /L`), custom `SHELL32.dll,207` folder icon, and Quick Access pin (with `-SkipProtocol`, `-SkipJunction`, and `-SkipQuickAccess` switches).
- [`Test-DemoSuite.ps1`](skills/alteryx-demo-builder/scripts/Test-DemoSuite.ps1) — Automated pre-delivery validator checking Alteryx Brand colors, `<MetaInfo>`, relative links, unresolved HTML placeholders, offline safety, and hardcoded path portability.

Located in [`skills/alteryx-macro-builder/scripts/`](skills/alteryx-macro-builder/scripts/):

- [`New-MacroIcon.ps1`](skills/alteryx-macro-builder/scripts/New-MacroIcon.ps1) — Generates a `1024×1024` yellow-circle RGBA PNG icon (or resizes an existing PNG) and embeds `171×171` (`<MacroImage>`) and `256×256` (canvas `<BG_Image>`) base64 PNGs into a `.yxmc`.

Located in [`skills/alteryx-macro-packager/scripts/`](skills/alteryx-macro-packager/scripts/):

- [`Test-YxiPackage.ps1`](skills/alteryx-macro-packager/scripts/Test-YxiPackage.ps1) — Inspects a built `.yxi` as a ZIP archive to verify `config.xml`, root `icon.png`, versioned macro path & `<Example>` link, localized `02 Learn_one_tool_at_a_time` `Samples/`, and zero leaked repository files.

Located in [`skills/alteryx-sdk-builder/scripts/`](skills/alteryx-sdk-builder/scripts/):

- [`Test-SdkYxiPackage.ps1`](skills/alteryx-sdk-builder/scripts/Test-SdkYxiPackage.ps1) — Inspects a built Platform SDK `.yxi` as a ZIP archive against all 6 verification gates (`Config.xml` metadata, root `icon.png`, `<ToolFolder>/` assets & `<Example>` link, 9 localized sample workflows under `02 Learn_one_tool_at_a_time/`, bundled sample data, and zero leaked/unpruned files).

Located in [`skills/alteryx-workflow-template/scripts/`](skills/alteryx-workflow-template/scripts/):

- [`New-AlteryxWorkflowTemplate.ps1`](skills/alteryx-workflow-template/scripts/New-AlteryxWorkflowTemplate.ps1) — PowerShell generator using `.NET` `System.Drawing` to render `1920×96` `BG_Image` and `160×82` `TemplateImage` base64 PNGs and write UTF-8 `.yxtd` templates.
- [`generate_template.py`](skills/alteryx-workflow-template/scripts/generate_template.py) — Python generator using `Pillow` (with automatic Windows PowerShell fallback) for `.yxtd` workflow templates.

## Installation

> **Prerequisite:** For the full experience, also install the official **[Alteryx plugin (`alteryx/skills`)](https://github.com/alteryx/skills)** and connect the Alteryx MCP server (Alteryx One MCP gateway and/or local Designer `alteryx-mcp-server`).

### Antigravity

```bash
agy plugin install https://github.com/Akaizoku/alteryx-agent-toolkit.git
```

### Codex

```bash
codex plugin marketplace add https://github.com/Akaizoku/alteryx-agent-toolkit.git
codex plugin add alteryx-agent-toolkit@alteryx-agent-toolkit
```

### Claude Code

```bash
claude plugin marketplace add https://github.com/Akaizoku/alteryx-agent-toolkit.git
claude plugin install alteryx-agent-toolkit@alteryx-agent-toolkit
```

### Claude Desktop

1. Open **Settings > Plugins**.
2. Click **Add > Add marketplace**.
3. Enter `https://github.com/Akaizoku/alteryx-agent-toolkit.git`, sync, and install **Alteryx Agent Toolkit**.

### OpenCode

Install the skills via `npx skills add https://github.com/Akaizoku/alteryx-agent-toolkit.git` (select **OpenCode** when prompted), or copy `skills/*` to `~/.config/opencode/skills/`.

### Mistral Vibe Desktop

Install the skills via `npx skills add https://github.com/Akaizoku/alteryx-agent-toolkit.git`, or copy `skills/*` to `~/.vibe/skills/`.

### Skills Only (Cursor, Gemini CLI, etc.)

```bash
npx skills add https://github.com/Akaizoku/alteryx-agent-toolkit.git
```

## Example Prompts

> - Build a complete Alteryx executive demo suite from `context.md` (or a customer or generic domain/use-case brief provided directly in the prompt) following the Alteryx Demo Builder structure
> - Build a generic Finance & Accounting Alteryx demo suite (no customer name or logo) with two complementary workflows, interactive HTML5 reports, and A4 PDF one-pagers
> - Generate the interactive `overview.html`, `summary.html` canvas briefs, and zero-flash `alteryx-chrome:` launcher for this demo suite
> - Audit this Alteryx demo repository for Alteryx Brand compliance, relative path portability, workflow XML standards, and output integrity
> - Build a standalone Alteryx macro (`.yxmc`) with Alteryx Brand layout, custom icon, schema-agnostic pass-through, and engine validation
> - Package this `.yxmc` macro into a complete `.yxi` GitHub repository with sample workflow, `PSAYX` build script, README, and automated Releases
> - Build and package a custom Alteryx Platform SDK v2 tool (Python SDK v2 + React UI SDK) with dual-mode AMP support, branded UI, `Open Example` sample workflow, pruned `.yxi` installer, and `AlteryxEngineCmd.exe` verification
> - Generate a custom `.yxtd` workflow template with an Ocean header banner and 5 stage containers following Alteryx Brand Guidelines

## Repository Structure

```text
alteryx-agent-toolkit/
├── .agents/
│   └── plugins/
│       └── marketplace.json                                    # Codex marketplace manifest
├── .claude-plugin/
│   ├── marketplace.json                                        # Claude Code / Desktop marketplace manifest
│   └── plugin.json                                             # Claude Code plugin manifest
├── .codex-plugin/
│   └── plugin.json                                             # Codex plugin manifest
├── assets/
│   └── logo.svg                                                # Plugin icon
├── .gitattributes                                              # LF line-ending normalization
├── .gitignore                                                  # Git ignore rules (including local agent files)
├── LICENSE                                                     # MIT License
├── plugin.json                                                 # Antigravity plugin manifest
├── README.md                                                   # Multi-platform plugin documentation
└── skills/
    ├── alteryx-brand-guidelines/
    │   ├── SKILL.md                                            # Official Alteryx Brand Guidelines skill
    │   └── references/
    │       ├── colors.md                                       # Color palette, tints, gradients & accessibility
    │       ├── grid.md                                         # 8px modular spacing & 12-column grid system
    │       ├── illustration.md                                 # Geometric shapes, icons & marketecture rules
    │       ├── logo.md                                         # Wordmark, Alteryx One & clear space rules
    │       ├── photography.md                                  # Portrait, stock & industry photography rules
    │       ├── typography.md                                   # Inter/Arial hierarchy, weights & localization
    │       └── voice-and-messaging.md                          # CODE tone of voice & brand messaging
    ├── alteryx-demo-builder/
    │   ├── SKILL.md                                            # Platform-agnostic Agent Skill playbook
    │   ├── references/
    │   │   ├── canvas-and-xml-standards.md                     # .yxmd / .yxwg layout, XML & native pipeline rules
    │   │   ├── documentation-and-ai-deliverables.md            # Dummy data, reset, README & AI script rules
    │   │   ├── explorer-box-and-html-reports.md                # IE11 Explorer Box, launcher & HTML5 report UX
    │   │   ├── one-pager-pdf-generation.md                     # Single-page A4 PDF one-pager & vector SVG spec
    │   │   └── verification-checklist.md                       # 4-gate pre-delivery verification checklist
    │   └── scripts/
    │       ├── Build-OpenInChrome.ps1                          # Zero-flash C# alteryx-chrome: launcher compiler
    │       ├── Register-AlteryxChromeProtocol.ps1              # Per-user HKCU protocol registration/uninstall
    │       ├── Set-DemoJunction.ps1                            # Optional C:\demo junction (+S via /L), SHELL32.dll,207 icon & Quick Access pin
    │       ├── Setup-DemoEnvironment.ps1                       # Optional manual setup (alteryx-chrome: + C:\demo junction)
    │       └── Test-DemoSuite.ps1                              # Automated pre-delivery demo suite auditor
    ├── alteryx-macro-builder/
    │   ├── SKILL.md                                            # Standalone .yxmc macro builder playbook
    │   ├── references/
    │   │   └── xml-and-interface-patterns.md                   # Header stack, MacroInput/Output, Select & Questions XML
    │   └── scripts/
    │       └── New-MacroIcon.ps1                               # 1024px RGBA icon generator & .yxmc base64 embedder
    ├── alteryx-macro-packager/
    │   ├── SKILL.md                                            # Macro repository & .yxi packaging playbook
    │   ├── references/
    │   │   └── repo-templates.md                               # Build-YXI.ps1, release.yml, README & hygiene templates
    │   └── scripts/
    │       └── Test-YxiPackage.ps1                             # Automated .yxi ZIP archive verifier
    ├── alteryx-sdk-builder/
    │   ├── SKILL.md                                            # Platform SDK v2 custom tool build & packaging playbook
    │   ├── references/
    │   │   ├── repo-templates.md                               # ayx_workspace.json, Build-YXI.ps1, release.yml & hygiene templates
    │   │   └── sdk-pitfalls.md                                 # AMP Engine, SdkToolTestService, CLI cache & pruning pitfalls
    │   └── scripts/
    │       └── Test-SdkYxiPackage.ps1                          # Automated 6-gate SDK .yxi ZIP archive verifier
    └── alteryx-workflow-template/
        ├── SKILL.md                                            # Custom .yxtd workflow template generator playbook
        ├── assets/
        │   └── alteryx-wordmark.png                            # Monochrome Alteryx wordmark asset
        ├── references/
        │   ├── brand-styling.md                                # Brand styling reference for .yxtd templates
        │   └── yxtd-schema.md                                  # .yxtd XML schema & 8px coordinate reference
        └── scripts/
            ├── generate_template.py                            # Python .yxtd generator (Pillow + PS fallback)
            └── New-AlteryxWorkflowTemplate.ps1                 # PowerShell .yxtd generator (System.Drawing)
```
