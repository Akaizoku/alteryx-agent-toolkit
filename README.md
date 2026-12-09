# Alteryx Agent Toolkit

[![Version](https://img.shields.io/badge/version-1.0.0-006FE5?style=flat-square)](https://github.com/Akaizoku/alteryx-agent-toolkit/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-1E1E1E?style=flat-square)](LICENSE)
[![Skills](https://img.shields.io/badge/skills-7-006FE5?style=flat-square)](#included-components)
[![Platforms](https://img.shields.io/badge/agents-Antigravity_%7C_Claude_%7C_Codex_%7C_OpenCode_%7C_Cursor-1E1E1E?style=flat-square)](#installation)
[![Showcase](https://img.shields.io/badge/showcase-GitHub_Pages-006FE5?style=flat-square)](https://akaizoku.github.io/alteryx-agent-toolkit/)

Turn a single prompt or company brief into **engine-verified, brand-compliant, 100% portable Alteryx deliverables**, from standalone production `.yxmd` workflows and executive demonstration suites to standalone `.yxmc` macros, pruned Platform SDK v2 `.yxi` tool installers, and custom `.yxtd` workflow templates.

**Alteryx Agent Toolkit** is an open-source companion plugin and skill suite for the official **[Alteryx plugin & skills (`alteryx/skills`)](https://github.com/alteryx/skills)** and the **Alteryx MCP server** (both the hosted Alteryx One MCP gateway and the local Alteryx Designer `alteryx-mcp-server`). Packaged for **Antigravity**, **Codex**, **Claude Code / Desktop**, **OpenCode**, **Mistral Vibe Desktop**, and generic Agent Skills tools.

> [!IMPORTANT]
> **Companion Relationship:** This repository does **not** replace the official Alteryx plugin or MCP server. It runs alongside them, leveraging official skills (`alteryx-designer`, `alteryx-asset-discovery`, `alteryx-insights`) and MCP workflow/asset/insights toolsets for core Alteryx interaction, execution, and validation while adding specialized playbooks, official brand standards, `.yxi` packaging pipelines, and automated verification scripts on top.

## Table of Contents <!-- omit in toc -->

1. [Why Alteryx Agent Toolkit](#why-alteryx-agent-toolkit)
2. [How It Fits Together](#how-it-fits-together)
3. [Official Alteryx Companion Plugin \& MCP Server](#official-alteryx-companion-plugin--mcp-server)
4. [Included Components](#included-components)
   1. [Skills](#skills)
   2. [Reference Guides](#reference-guides)
   3. [Helper Scripts](#helper-scripts)
5. [Installation](#installation)
   1. [Antigravity](#antigravity)
   2. [Codex](#codex)
   3. [Claude Code](#claude-code)
   4. [Claude Desktop](#claude-desktop)
   5. [OpenCode](#opencode)
   6. [Mistral Vibe Desktop](#mistral-vibe-desktop)
   7. [Skills Only (Cursor, Gemini CLI, etc.)](#skills-only-cursor-gemini-cli-etc)
6. [Example Prompts](#example-prompts)
   1. [Build an Executive Demo Suite](#build-an-executive-demo-suite)
   2. [Build a Standalone Workflow](#build-a-standalone-workflow)
   3. [Build a Reusable Macro](#build-a-reusable-macro)
   4. [Package a Macro as a `.yxi`](#package-a-macro-as-a-yxi)
   5. [Build a Custom Platform SDK Tool](#build-a-custom-platform-sdk-tool)
   6. [Generate a Branded Workflow Template](#generate-a-branded-workflow-template)
   7. [Apply Alteryx Brand Guidelines](#apply-alteryx-brand-guidelines)
7. [Repository Structure](#repository-structure)

## Why Alteryx Agent Toolkit

Raw LLM prompting can sketch workflow XML, but shipping production-grade Alteryx assets requires strict canvas geometry, AMP Engine compatibility, clean packaging, and repeatable verification. This toolkit encodes those standards into deterministic playbooks and audit scripts.

| Deliverable | Raw Ad-Hoc Prompting | With Alteryx Agent Toolkit |
| :--- | :--- | :--- |
| **Standalone Workflows (`.yxmd`)** | Unstyled canvases, overlapping tools/containers, clipped comments, backward wires, hardcoded paths | Branded `1200px` header stack, uniform `ToolContainer`s (`12×12` spacers, `12px` gaps), `12px`-grid tool spacing, forward-only wires, `<MetaInfo>`, and `Test-Workflow.ps1` + engine verification |
| **Executive Demo Suites** | Unstyled canvases, hardcoded local paths, broken IE11 Explorer Box HTML, manual docs | Alteryx-branded `.yxmd` canvas (via `alteryx-workflow-builder`), IE11-safe Explorer Box, offline-safe HTML report, PDF one-pager |
| **Standalone Macros (`.yxmc`)** | Fragile `<Questions>` XML, schema drift, missing icons, untested in Engine | Schema-agnostic pass-through hygiene, embedded icon (`New-MacroIcon.ps1`), and end-to-end `AlteryxEngineCmd.exe` verification |
| **Macro Packaging (`.yxi`)** | Manual zipping, leaked source files, broken `Open Example` links | Local `PSAYX` build script, localized `02 Learn_one_tool_at_a_time` samples, wired `Open Example` link, and ZIP audit (`Test-YxiPackage.ps1`) |
| **Platform SDK Tools (`.yxi`)** | AMP Engine `0xC0000005` crashes, unpruned `site-packages`, UI/backend drift | Dual-mode `PluginV2` + `AMPProviderV2`, branded React UI, pruned `.yxi` archive, and 6-gate verification (`Test-SdkYxiPackage.ps1`) |
| **Workflow Templates (`.yxtd`)** | Manual image sizing and inconsistent colors across teams | Pixel-accurate `1920×96` `BG_Image` & `160×82` `TemplateImage` banners on the 8px grid, aligned with official Alteryx Brand Guidelines |

## How It Fits Together

```mermaid
flowchart LR
    Agent["Your AI Agent<br/>(Antigravity · Claude · Codex<br/>OpenCode · Mistral · Cursor)"]

    subgraph Foundation["Official Alteryx Foundation"]
        OfficialSkills["alteryx/skills<br/>(designer · asset-discovery · insights)"]
        MCP["Alteryx MCP Server<br/>(Alteryx One & Local Designer)"]
    end

    subgraph Toolkit["Alteryx Agent Toolkit (This Repo)"]
        Skills["7 Specialized Skills<br/>(workflow · demo · macro<br/>packager · sdk · template · brand)"]
        Gates["Verification & Build Scripts<br/>(AlteryxEngineCmd + PS1/Py Audits)"]
    end

    subgraph Outputs["Validated Deliverables"]
        Demo["Workflows & Demo Suites<br/>(.yxmd + HTML + PDF)"]
        Tools["Custom Tools & Macros<br/>(.yxmc & .yxi Installers)"]
        Templates["Branded Templates<br/>(.yxtd & Visual Assets)"]
    end

    Agent --> OfficialSkills
    Agent --> MCP
    Agent --> Skills
    Skills -.->|leverages| OfficialSkills
    Skills -.->|leverages| MCP
    Skills --> Gates
    Gates --> Demo
    Gates --> Tools
    Gates --> Templates
```

## Official Alteryx Companion Plugin & MCP Server

**Alteryx Agent Toolkit** is built as a **companion** to the official **[Alteryx skills/plugin (`alteryx/skills`)](https://github.com/alteryx/skills)** and the **Alteryx MCP server**. Install and connect the official Alteryx plugin alongside this toolkit so agents can leverage its skills and toolsets end-to-end:

- **Official Alteryx Skills & Plugin ([`alteryx/skills`](https://github.com/alteryx/skills)):**
  - `alteryx-designer`: Leveraged by `alteryx-workflow-builder`, `alteryx-demo-builder`, `alteryx-macro-builder`, `alteryx-macro-packager`, and `alteryx-sdk-builder` for workflow authoring, MCP workflow tool operations, local Designer sample inspection (`Find-DesignerSampleWorkflows.ps1`), and local engine execution/validation (`Invoke-AlteryxWorkflow.ps1` / `AlteryxEngineCmd.exe`).
  - `alteryx-asset-discovery`: Leveraged to discover and verify existing governed workflows, macros, and dataset schemas in Alteryx One before building or extending solutions.
  - `alteryx-insights`: Leveraged to query governed datasets and generate Auto Insights analyses alongside generated demo suites and workflows.
- **Alteryx MCP Server:**
  - **Alteryx One MCP gateway (`alteryx`)**: Provides OAuth-authenticated MCP toolsets for governed asset discovery, workflow creation/execution, and Auto Insights in Alteryx One.
  - **Local Alteryx Designer MCP server (`alteryx-mcp-server` / `alteryx-local`, Designer 2026.2+)**: Provides local MCP workflow authoring, editing, and execution toolsets on Windows machines with Alteryx Designer installed.

## Included Components

| Component | Name | Description |
| :--- | :--- | :--- |
| **Skill** | `alteryx-workflow-builder` | Build, format, refactor, and validate standalone production-ready `.yxmd` workflows with Alteryx Brand `1200px` header stack, uniform stage `ToolContainer`s (`12×12` spacers, `12px` gaps), `12px`-grid tool spacing, forward-only wires, `Message` warnings, `<MetaInfo>`, and automated `Test-Workflow.ps1` + engine verification |
| **Skill** | `alteryx-demo-builder` | Master `SKILL.md` playbook layering the canonical demo directory structure, `summary.html` / `overview.html` IE11-safe Explorer Box UI, approved custom `.yxi` tools (`HTMLReport`, ECB/BoE FX), HTML reports, PDF one-pagers, `demo.md`, and 4-gate pre-delivery verification on top of `alteryx-workflow-builder` |
| **Skill** | `alteryx-macro-builder` | Build, configure, and validate a standalone production-ready Alteryx Designer Desktop macro (`.yxmc`) with Alteryx Brand layout, custom embedded icon, schema hygiene, and `AlteryxEngineCmd.exe` verification |
| **Skill** | `alteryx-macro-packager` | Package a standalone `.yxmc` macro locally as a verified `.yxi` Tool Installer with a branded sample workflow, wired `Open Example` link, localized samples, `PSAYX` build script, and `.yxi` archive verification |
| **Skill** | `alteryx-sdk-builder` | Build, style, test, and package custom Alteryx Platform SDK v2 tools (Python SDK v2 + React UI SDK) as lean, pruned, engine-verified `.yxi` Tool Installers |
| **Skill** | `alteryx-brand-guidelines` | Official Alteryx Brand Guidelines covering the color palette, Sunrise gradient, logo usage, typography, illustration, photography, 8px/12-column grid, and CODE brand voice/messaging |
| **Skill** | `alteryx-workflow-template` | Generate and customize Alteryx Designer Desktop workflow templates (`.yxtd`) with embedded base64 PNG header banners (`BG_Image`), gallery thumbnails (`TemplateImage`), and 8px-grid stage `ToolContainer`s |
| **References** | `references/*.md` | Modular technical specifications covering demo canvas XML, Explorer Box & HTML reports, PDF one-pagers, data/documentation/AI deliverables, macro XML & interface patterns, macro repo templates, official brand rules, and `.yxtd` schema |
| **Scripts** | `scripts/*` | Reusable PowerShell and Python scripts for demo setup/auditing, macro icon rendering/embedding, `.yxi` package verification, and `.yxtd` workflow template generation |

### Skills

- `alteryx-workflow-builder` ([`skills/alteryx-workflow-builder/SKILL.md`](skills/alteryx-workflow-builder/SKILL.md)): Guides agents across 5 phases to build, format, refactor, and validate standalone, brand-compliant `.yxmd` workflows (without demo-suite wrappers).
- `alteryx-demo-builder` ([`skills/alteryx-demo-builder/SKILL.md`](skills/alteryx-demo-builder/SKILL.md)): Guides agents end-to-end across 9 phases from `context.md`, prompt-provided company context, or a generic domain/use-case brief (no company name or logo required) through workflow execution (via `alteryx-workflow-builder`), PDF one-pager generation, and automated verification.
- `alteryx-macro-builder` ([`skills/alteryx-macro-builder/SKILL.md`](skills/alteryx-macro-builder/SKILL.md)): Guides agents across 6 phases to build, style, configure, and engine-validate a single standalone `.yxmc` macro.
- `alteryx-macro-packager` ([`skills/alteryx-macro-packager/SKILL.md`](skills/alteryx-macro-packager/SKILL.md)): Guides agents across 4 phases to package a `.yxmc` macro locally into a verified `.yxi` Tool Installer with a branded sample workflow, `PSAYX` build script, and ZIP archive verification.
- `alteryx-sdk-builder` ([`skills/alteryx-sdk-builder/SKILL.md`](skills/alteryx-sdk-builder/SKILL.md)): Guides agents across 6 phases to build, brand, unit-test, prune, package, and `AlteryxEngineCmd.exe`-verify custom Alteryx Platform SDK v2 (Python SDK v2 + React UI SDK) tools as `.yxi` installers.
- `alteryx-brand-guidelines` ([`skills/alteryx-brand-guidelines/SKILL.md`](skills/alteryx-brand-guidelines/SKILL.md)): Applies official Alteryx Brand Guidelines across visual and written assets.
- `alteryx-workflow-template` ([`skills/alteryx-workflow-template/SKILL.md`](skills/alteryx-workflow-template/SKILL.md)): Generates brand-compliant `.yxtd` workflow templates with pixel-accurate `BG_Image` and `TemplateImage` base64 PNGs.

### Reference Guides

Located in [`skills/alteryx-workflow-builder/references/`](skills/alteryx-workflow-builder/references/):

- [`canvas-and-xml-standards.md`](skills/alteryx-workflow-builder/references/canvas-and-xml-standards.md): Standalone `.yxmd` `1200px` header stack, uniform top- and bottom-aligned stage `ToolContainer`s (`y="216"`, `12×12` whitespace spacers, `12px` container gaps), `12px`-grid tool spacing (`5` / `9` grid spaces), named multi-input wires, `Wireless="True"`, `Message` exception warnings, `<MetaInfo>`, and formatted Excel range overwrite.

Located in [`skills/alteryx-demo-builder/references/`](skills/alteryx-demo-builder/references/):

- [`canvas-and-xml-standards.md`](skills/alteryx-demo-builder/references/canvas-and-xml-standards.md): Demo-suite delta extending `alteryx-workflow-builder` (`summary.html` `1200×336` `HtmlBox` shifting stage containers to `y="557"` / comments to `y="606"`, `<Suite> Demo Overview.yxmd`, approved `.yxi` XML contracts for `HTMLReport`/`ECB`/`BoE`, native HTML fallback, and `.yxwg` workflow group).
- [`explorer-box-and-html-reports.md`](skills/alteryx-demo-builder/references/explorer-box-and-html-reports.md): IE11/Trident layout and `fitToBox()` zoom lock for `overview.html` (`1200×1092`) and `summary.html` (`1200×336`), `alteryx-chrome:` protocol resolution, and offline-safe interactive HTML executive report UX standards.
- [`one-pager-pdf-generation.md`](skills/alteryx-demo-builder/references/one-pager-pdf-generation.md): Automated single-page PDF one-pager workflow: headless Chrome output screenshots, inline `.yxmd` vector SVG diagrams, Alteryx Brand layout, single-page PDF printing, and `794×1123` PNG visual verification.
- [`documentation-and-ai-deliverables.md`](skills/alteryx-demo-builder/references/documentation-and-ai-deliverables.md): Deterministic Python dummy data (`uv run --with openpyxl`), `Reset-DemoEnvironment.ps1`, AI-ready CSVs, non-expert `README.md` with Mermaid flows and domain-only glossary, and `demo.md` (Great Demo! configuration & live presenter script).
- [`verification-checklist.md`](skills/alteryx-demo-builder/references/verification-checklist.md): Four-gate pre-delivery audit checklist (Brand/XML, Alteryx Engine execution, Output integrity, and Portability & Links).

Located in [`skills/alteryx-macro-builder/references/`](skills/alteryx-macro-builder/references/):

- [`xml-and-interface-patterns.md`](skills/alteryx-macro-builder/references/xml-and-interface-patterns.md): Concrete XML snippets for the `1200px` header stack + canvas icon `TextBox`, schema-agnostic `MacroInput`/`MacroOutput`, `AlteryxSelect` + `Action` caveat workarounds, `<Questions>`, `<Constants>`, and `<MetaInfo>`.

Located in [`skills/alteryx-macro-packager/references/`](skills/alteryx-macro-packager/references/):

- [`repo-templates.md`](skills/alteryx-macro-packager/references/repo-templates.md): Ready-to-use templates for `Resources/Build-YXI.ps1` and local package `README.md`.

Located in [`skills/alteryx-sdk-builder/references/`](skills/alteryx-sdk-builder/references/):

- [`sdk-pitfalls.md`](skills/alteryx-sdk-builder/references/sdk-pitfalls.md): Compact reference covering deferred connected metadata push (`0xC0000005` prevention), defensive `AMPEnvironmentV2` access, portable path sanitization, `SdkToolTestService` caveats, `02 Learn_one_tool_at_a_time` `<Example>` paths, `ayx_plugin_cli` cache hygiene, anchored `^Resources` leak checks, and safe `site-packages` pruning.
- [`repo-templates.md`](skills/alteryx-sdk-builder/references/repo-templates.md): Parameterized templates for `ayx_workspace.json`, `backend/setup.py`, `Resources/Build-YXI.ps1`, `Resources/Test-YXI.ps1`, `.github/workflows/release.yml`, `.gitattributes`, `.gitignore`, MIT `LICENSE`, and `README.md`.

Located in [`skills/alteryx-brand-guidelines/references/`](skills/alteryx-brand-guidelines/references/):

- [`colors.md`](skills/alteryx-brand-guidelines/references/colors.md), [`logo.md`](skills/alteryx-brand-guidelines/references/logo.md), [`typography.md`](skills/alteryx-brand-guidelines/references/typography.md), [`illustration.md`](skills/alteryx-brand-guidelines/references/illustration.md), [`photography.md`](skills/alteryx-brand-guidelines/references/photography.md), [`grid.md`](skills/alteryx-brand-guidelines/references/grid.md), and [`voice-and-messaging.md`](skills/alteryx-brand-guidelines/references/voice-and-messaging.md): Detailed specifications for the official Alteryx Brand Guidelines.

Located in [`skills/alteryx-workflow-template/references/`](skills/alteryx-workflow-template/references/):

- [`brand-styling.md`](skills/alteryx-workflow-template/references/brand-styling.md): Alteryx Brand Guidelines mapping for `.yxtd` banners, typography, shapes, and stage containers.
- [`yxtd-schema.md`](skills/alteryx-workflow-template/references/yxtd-schema.md): `.yxtd` XML schema, 8px modular coordinates, `<MetaInfo>`, and `<Template>` reference.

### Helper Scripts

Located in [`skills/alteryx-workflow-builder/scripts/`](skills/alteryx-workflow-builder/scripts/):

- [`Test-Workflow.ps1`](skills/alteryx-workflow-builder/scripts/Test-Workflow.ps1): Automated standalone `.yxmd` validator checking legacy colors, AMP/E2 settings, `<MetaInfo>`, `<Shape shape="3" />`, container alignment & `12px` gaps, GDI+ comment non-truncation, `120px`/`168px` tool spacing, backward wires, named multi-input connections, and relative path portability.

Located in [`skills/alteryx-demo-builder/scripts/`](skills/alteryx-demo-builder/scripts/):

- [`Build-OpenInChrome.ps1`](skills/alteryx-demo-builder/scripts/Build-OpenInChrome.ps1): Compiles the zero-flash C# `WindowsApplication` `OpenInChrome.exe` launcher for `alteryx-chrome:` URIs.
- [`Register-AlteryxChromeProtocol.ps1`](skills/alteryx-demo-builder/scripts/Register-AlteryxChromeProtocol.ps1): Per-user `HKCU` registration and `-Uninstall` script (no admin rights required).
- [`Set-DemoJunction.ps1`](skills/alteryx-demo-builder/scripts/Set-DemoJunction.ps1): Optional user-run script that creates or updates the `C:\demo` NTFS directory junction targeting the demo repository, runs `attrib +S C:\demo /L` on the junction link itself, assigns the `%SystemRoot%\System32\SHELL32.dll,207` folder icon via `desktop.ini`, and pins `C:\demo` to File Explorer Quick Access.
- [`Setup-DemoEnvironment.ps1`](skills/alteryx-demo-builder/scripts/Setup-DemoEnvironment.ps1): Optional manual demo setup script that registers `alteryx-chrome:` and configures the `C:\demo` NTFS junction (`attrib +S C:\demo /L`), custom `SHELL32.dll,207` folder icon, and Quick Access pin (with `-SkipProtocol`, `-SkipJunction`, and `-SkipQuickAccess` switches).
- [`Test-DemoSuite.ps1`](skills/alteryx-demo-builder/scripts/Test-DemoSuite.ps1): Automated pre-delivery validator delegating core `.yxmd` checks to `Test-Workflow.ps1` and checking demo-specific requirements (`summary.html` `HtmlBox`, approved `.yxi` tools, PDF one-pagers, `.yxwg`, unresolved HTML placeholders, offline safety, EUC messaging, and portability).

Located in [`skills/alteryx-macro-builder/scripts/`](skills/alteryx-macro-builder/scripts/):

- [`New-MacroIcon.ps1`](skills/alteryx-macro-builder/scripts/New-MacroIcon.ps1): Generates a `1024×1024` yellow-circle RGBA PNG icon (or resizes an existing PNG) and embeds `171×171` (`<MacroImage>`) and `256×256` (canvas `<BG_Image>`) base64 PNGs into a `.yxmc`.

Located in [`skills/alteryx-macro-packager/scripts/`](skills/alteryx-macro-packager/scripts/):

- [`Test-YxiPackage.ps1`](skills/alteryx-macro-packager/scripts/Test-YxiPackage.ps1): Inspects a built `.yxi` as a ZIP archive to verify `config.xml`, root `icon.png`, versioned macro path & `<Example>` link, localized `02 Learn_one_tool_at_a_time` `Samples/`, and zero leaked repository files.

Located in [`skills/alteryx-sdk-builder/scripts/`](skills/alteryx-sdk-builder/scripts/):

- [`Test-SdkYxiPackage.ps1`](skills/alteryx-sdk-builder/scripts/Test-SdkYxiPackage.ps1): Inspects a built Platform SDK `.yxi` as a ZIP archive against all 6 verification gates (`Config.xml` metadata, root `icon.png`, `<ToolFolder>/` assets & `<Example>` link, 9 localized sample workflows under `02 Learn_one_tool_at_a_time/`, bundled sample data, and zero leaked/unpruned files).

Located in [`skills/alteryx-workflow-template/scripts/`](skills/alteryx-workflow-template/scripts/):

- [`New-AlteryxWorkflowTemplate.ps1`](skills/alteryx-workflow-template/scripts/New-AlteryxWorkflowTemplate.ps1): PowerShell generator using `.NET` `System.Drawing` to render `1920×96` `BG_Image` and `160×82` `TemplateImage` base64 PNGs and write UTF-8 `.yxtd` templates.
- [`generate_template.py`](skills/alteryx-workflow-template/scripts/generate_template.py): Python generator using `Pillow` (with automatic Windows PowerShell fallback) for `.yxtd` workflow templates.

## Installation

> [!NOTE]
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

Install the skills via `npx skills add https://github.com/Akaizoku/alteryx-agent-toolkit.git` (select **Mistral Vibe** when prompted), or copy `skills/*` to `~/.vibe/skills/`.

### Skills Only (Cursor, Gemini CLI, etc.)

```bash
npx skills add https://github.com/Akaizoku/alteryx-agent-toolkit.git
```

## Example Prompts

The skills already handle Alteryx layout, branding, packaging, and verification standards, so your prompts can stay short and natural.

### Build an Executive Demo Suite

> Build an Alteryx demo suite from `context.md`.

### Build a Standalone Workflow

> Build an Alteryx workflow for monthly invoice reconciliation.

### Build a Reusable Macro

> Build a standalone Alteryx macro that validates and standardizes currency codes.

### Package a Macro as a `.yxi`

> Package this macro as an Alteryx `.yxi` installer.

### Build a Custom Platform SDK Tool

> Build and package a custom Alteryx SDK tool that fetches data from our internal REST API.

### Generate a Branded Workflow Template

> Generate a custom Alteryx workflow template for Finance with 5 stages.

### Apply Alteryx Brand Guidelines

> Review and restyle this HTML report and documentation to match Alteryx Brand Guidelines.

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
├── docs/
│   └── index.html                                              # GitHub Pages visual showcase site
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
    │   │   ├── explorer-box-and-html-reports.md                # IE11 Explorer Box, launcher & HTML report UX
    │   │   ├── one-pager-pdf-generation.md                     # Single-page PDF one-pager & vector SVG spec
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
    │   ├── SKILL.md                                            # Local macro .yxi packaging playbook
    │   ├── references/
    │   │   └── repo-templates.md                               # Build-YXI.ps1 & local README templates
    │   └── scripts/
    │       └── Test-YxiPackage.ps1                             # Automated .yxi ZIP archive verifier
    ├── alteryx-sdk-builder/
    │   ├── SKILL.md                                            # Platform SDK v2 custom tool build & packaging playbook
    │   ├── references/
    │   │   ├── repo-templates.md                               # ayx_workspace.json, Build-YXI.ps1, release.yml & hygiene templates
    │   │   └── sdk-pitfalls.md                                 # AMP Engine, SdkToolTestService, CLI cache & pruning pitfalls
    │   └── scripts/
    │       └── Test-SdkYxiPackage.ps1                          # Automated 6-gate SDK .yxi ZIP archive verifier
    ├── alteryx-workflow-builder/
    │   ├── SKILL.md                                            # Standalone .yxmd workflow builder & formatter playbook
    │   ├── references/
    │   │   └── canvas-and-xml-standards.md                     # Standalone .yxmd header, containers, spacing, wires & XML rules
    │   └── scripts/
    │       └── Test-Workflow.ps1                               # Automated standalone .yxmd XML, layout & portability auditor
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
