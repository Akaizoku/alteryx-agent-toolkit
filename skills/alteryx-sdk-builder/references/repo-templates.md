# Alteryx Platform SDK Tool — Repository Templates

Parameterized templates for `alteryx-sdk-builder`. Replace `<ToolName>`, `<tool-slug>`, `<tool_module>`, `<CategoryName>`, `<Author>`, `<Year>`, `<PackageDescription>`, `<ToolDescription>`, `<Version>`, `<owner>`, and `<repo>` with target tool values.

---

## 1. `ayx_workspace.json`

Use **3-part semantic versioning** (`1.0.0`) so `<ToolName>_1_0_0` matches Git release tags (`v1.0.0`) and `backend/setup.py`:

```json
{
    "name": "Alteryx<ToolName>",
    "tool_category": "<CategoryName>",
    "package_icon_path": "Resources\\icon.png",
    "author": "<Author>",
    "company": "Alteryx",
    "copyright": "<Year>",
    "description": "<PackageDescription>",
    "ayx_cli_version": "1.4.0",
    "backend_language": "python",
    "backend_language_settings": {
        "python_version": "3.13",
        "requirements_local_path": "backend\\requirements-local.txt",
        "requirements_thirdparty_path": "backend\\requirements-thirdparty.txt"
    },
    "tools": {
        "<ToolName>": {
            "backend": {
                "tool_module": "ayx_plugins",
                "tool_class_name": "<ToolName>"
            },
            "ui": {},
            "configuration": {
                "long_name": "<ToolName>",
                "description": "<ToolDescription>",
                "version": "1.0.0",
                "search_tags": ["<tag1>", "<tag2>"],
                "help_url": "https://github.com/<owner>/<repo>",
                "icon_path": "Resources\\icon.png",
                "input_anchors": {
                    "Input": {
                        "label": "",
                        "allow_multiple": false,
                        "optional": true
                    }
                },
                "output_anchors": {
                    "Output": {
                        "label": "",
                        "allow_multiple": false,
                        "optional": false
                    }
                },
                "dcm_namespace": "",
                "writes_output_data": false
            }
        }
    },
    "tool_version": "1.0.0"
}
```

---

## 2. `backend/setup.py` & `pyproject.toml`

### `backend/setup.py`

```python
"""Alteryx <ToolName> Python SDK v2 backend package."""

from setuptools import find_packages, setup

SUMMARY = (__doc__ or "").splitlines()[0]

setup(
    name="ayx_plugins",
    version="1.0.0",
    description=SUMMARY,
    packages=find_packages(exclude=["tests", "tests.*"]),
    include_package_data=True,
    python_requires=">=3.10",
)
```

### `pyproject.toml`

```toml
[tool.pytest.ini_options]
pythonpath = ["backend"]
testpaths = ["backend/tests"]
```

---

## 3. `Resources/Build-YXI.ps1`

Canonical test + UI build + cache hygiene + `ayx_plugin_cli` + staging + `<Example>` injection + 9-locale duplication + safe `site-packages` pruning + repackage + verification script:

```powershell
<#
.SYNOPSIS
    Tests, builds, prunes, packages, and verifies the Alteryx<ToolName>.yxi Tool Installer.
#>
[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$Version = "1.0.0",

    [Parameter(Mandatory = $false)]
    [string]$PythonPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$PackageName  = "Alteryx<ToolName>"
$ToolName     = "<ToolName>"
$CategoryName = "<CategoryName>"
$Author       = "<Author>"

$Root = Split-Path -Parent $PSScriptRoot
if (-not $PythonPath) {
    $venvPython = Join-Path $Root ".venv\Scripts\python.exe"
    if (Test-Path -LiteralPath $venvPython) {
        $PythonPath = $venvPython
    }
    else {
        $PythonPath = (Get-Command python -ErrorAction Stop).Source
    }
}

$versionSlug = $Version -replace '\.', '_'
$toolFolder  = "${ToolName}_${versionSlug}"

# 1. Sync version in ayx_workspace.json
$workspacePath = Join-Path $Root "ayx_workspace.json"
$workspace = Get-Content -LiteralPath $workspacePath -Raw -Encoding UTF8 | ConvertFrom-Json
$workspace.tool_version = $Version
$workspace.tools.$ToolName.configuration.version = $Version
$workspace | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $workspacePath -Encoding UTF8

# 2. Conditional SUBST if workspace path contains spaces (ayx_plugin_cli 1.4.0 workaround)
$substDrive = $null
$workRoot   = $Root
if ($Root -match '\s') {
    $usedLetters = @((Get-PSDrive -PSProvider FileSystem).Name)
    foreach ($code in [int][char]'Z'..[int][char]'D') {
        $letter = [string][char]$code
        if ($letter -notin $usedLetters) {
            $substDrive = "${letter}:"
            break
        }
    }
    if (-not $substDrive) {
        throw "No free drive letter available for SUBST workaround."
    }
    & subst $substDrive $Root
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to map SUBST drive $substDrive to $Root."
    }
    $workRoot = "$substDrive\"
    if ($PythonPath.StartsWith($Root, [System.StringComparison]::OrdinalIgnoreCase)) {
        $PythonPath = $substDrive + $PythonPath.Substring($Root.Length)
    }
}

try {
    Push-Location -LiteralPath $workRoot
    try {
        # 3. Unit tests & React UI production build
        & $PythonPath -m pytest .\backend\tests -p no:cacheprovider
        if ($LASTEXITCODE -ne 0) { throw "pytest failed." }

        & npm run build --prefix ".\ui\$ToolName"
        if ($LASTEXITCODE -ne 0) { throw "UI build failed." }

        # 4. Cache hygiene for ayx_plugin_cli
        $cacheDist = Join-Path $workRoot ".ayx_cli.cache\dist"
        if (Test-Path -LiteralPath $cacheDist) {
            # Prevent stale local ayx_plugins package
            Get-ChildItem -LiteralPath $cacheDist -Filter "ayx_plugins*" -Force -ErrorAction SilentlyContinue |
                Remove-Item -Recurse -Force

            # Prevent Windows WinError 5 when requirements-thirdparty.txt updates
            $reqThirdParty = Join-Path $workRoot "backend\requirements-thirdparty.txt"
            $sdkInit       = Join-Path $cacheDist "ayx_python_sdk\__init__.py"
            if ((Test-Path -LiteralPath $reqThirdParty) -and (Test-Path -LiteralPath $sdkInit)) {
                if ((Get-Item -LiteralPath $reqThirdParty).LastWriteTimeUtc -gt (Get-Item -LiteralPath $sdkInit).LastWriteTimeUtc) {
                    Remove-Item -LiteralPath $cacheDist -Recurse -Force
                }
            }
        }

        # 5. Generate configs & raw .yxi via ayx_plugin_cli
        & $PythonPath -m ayx_plugin_cli generate-config-files
        if ($LASTEXITCODE -ne 0) { throw "ayx_plugin_cli generate-config-files failed." }

        & $PythonPath -m ayx_plugin_cli create-yxi
        if ($LASTEXITCODE -ne 0) { throw "ayx_plugin_cli create-yxi failed." }
    }
    finally {
        Pop-Location
    }

    # 6. Staging & Enrichment (YXI/)
    $rawYxi  = Join-Path $Root "build\yxi\${PackageName}.yxi"
    $stage   = Join-Path $Root "YXI"
    $outYxi  = Join-Path $Root "${PackageName}.yxi"

    if (-not (Test-Path -LiteralPath $rawYxi)) {
        throw "Expected raw YXI at $rawYxi not found."
    }
    if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
    if (Test-Path -LiteralPath $outYxi) { Remove-Item -LiteralPath $outYxi -Force }

    [System.IO.Compression.ZipFile]::ExtractToDirectory($rawYxi, $stage)
    Copy-Item -LiteralPath (Join-Path $Root "Resources\icon.png") -Destination (Join-Path $stage "icon.png") -Force

    # Inject <Example> into <ToolFolder>Config.xml
    $toolConfigPath = Join-Path $stage "${toolFolder}\${toolFolder}Config.xml"
    [xml]$toolCfg = Get-Content -LiteralPath $toolConfigPath -Raw -Encoding UTF8
    $metaInfo = $toolCfg.AlteryxJavaScriptPlugin.Properties.MetaInfo
    $existingExample = $metaInfo.SelectSingleNode("Example")
    if ($existingExample) { [void]$metaInfo.RemoveChild($existingExample) }
    $exNode = $toolCfg.CreateElement("Example")
    $descNode = $toolCfg.CreateElement("Description")
    $descNode.InnerText = "Open Example"
    $fileNode = $toolCfg.CreateElement("File")
    $fileNode.InnerText = "${CategoryName}\${ToolName} Example Workflow.yxmd"
    [void]$exNode.AppendChild($descNode)
    [void]$exNode.AppendChild($fileNode)
    [void]$metaInfo.AppendChild($exNode)
    $toolCfg.Save($toolConfigPath)

    # Copy Samples/, sync tool folder & version in English sample, and localize to 8 other locales
    $srcSamples = Join-Path $Root "Samples"
    $dstSamples = Join-Path $stage "Samples"
    if (Test-Path -LiteralPath $srcSamples) {
        Copy-Item -LiteralPath $srcSamples -Destination $dstSamples -Recurse -Force
        $enSample = Join-Path $dstSamples "en\02 Learn_one_tool_at_a_time\${CategoryName}\${ToolName} Example Workflow.yxmd"
        if (Test-Path -LiteralPath $enSample) {
            $xmlText = Get-Content -LiteralPath $enSample -Raw -Encoding UTF8
            $xmlText = [regex]::Replace($xmlText, 'Plugin="' + [regex]::Escape($ToolName) + '_\d+_\d+_\d+"', "Plugin=`"$toolFolder`"")
            $xmlText = [regex]::Replace($xmlText, 'PluginDir="' + [regex]::Escape($ToolName) + '_\d+_\d+_\d+"', "PluginDir=`"$toolFolder`"")
            $xmlText = [regex]::Replace($xmlText, '<ToolVersion Value="\d+\.\d+\.\d+" />', "<ToolVersion Value=`"$Version`" />")
            Set-Content -LiteralPath $enSample -Value $xmlText -Encoding UTF8 -NoNewline
        }
        foreach ($lang in @("de", "es", "fr", "it", "ja", "pt", "xx", "zh")) {
            $langDir = Join-Path $dstSamples $lang
            if (-not (Test-Path -LiteralPath $langDir)) {
                Copy-Item -LiteralPath (Join-Path $dstSamples "en") -Destination $langDir -Recurse -Force
            }
        }
    }

    # 7. Safe site-packages pruning
    $sitePackages = Join-Path $stage "${toolFolder}\site-packages"
    if (Test-Path -LiteralPath $sitePackages) {
        Get-ChildItem -LiteralPath $sitePackages -Directory -Recurse -Force -Filter "__pycache__" |
            Remove-Item -Recurse -Force
        Get-ChildItem -LiteralPath $sitePackages -File -Recurse -Force -Include "*.pyc", "*.pyo" |
            Remove-Item -Force

        $sdkDocs = Join-Path $sitePackages "ayx_python_sdk\docs"
        if (Test-Path -LiteralPath $sdkDocs) { Remove-Item -LiteralPath $sdkDocs -Recurse -Force }

        $spBin = Join-Path $sitePackages "bin"
        if (Test-Path -LiteralPath $spBin) { Remove-Item -LiteralPath $spBin -Recurse -Force }

        Get-ChildItem -LiteralPath $sitePackages -Directory -Recurse -Force |
            Where-Object {
                ($_.Name -in @("tests", "benchmarks", "include")) -and
                ($_.FullName -notmatch '\\ayx_plugins(\\|$)')
            } |
            Sort-Object { $_.FullName.Length } -Descending |
            ForEach-Object {
                if (Test-Path -LiteralPath $_.FullName) { Remove-Item -LiteralPath $_.FullName -Recurse -Force }
            }

        Get-ChildItem -LiteralPath $sitePackages -File -Recurse -Force -Include "*.lib", "*.a", "*.h", "*.hpp", "*.c", "*.cpp", "*.pyx", "*.pxd" |
            Where-Object { $_.FullName -notmatch '\\ayx_plugins(\\|$)' } |
            Remove-Item -Force
    }

    # 8. Repackage with CompressionLevel::Optimal & cleanup
    [System.IO.Compression.ZipFile]::CreateFromDirectory(
        $stage,
        $outYxi,
        [System.IO.Compression.CompressionLevel]::Optimal,
        $false
    )

    foreach ($tmp in @($stage, (Join-Path $Root "build"), (Join-Path $Root "main.pyz"), (Join-Path $Root "backend\build"))) {
        if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
    }
    Get-ChildItem -LiteralPath (Join-Path $Root "backend") -Directory -Filter "*.egg-info" -Force -ErrorAction SilentlyContinue |
        Remove-Item -Recurse -Force
    $gitDir = Join-Path $Root ".git"
    Get-ChildItem -LiteralPath $Root -Filter "*.bak" -File -Recurse -Force |
        Where-Object { $_.FullName -notlike "${gitDir}*" } |
        Remove-Item -Force

    # 9. Automated archive verification
    & (Join-Path $PSScriptRoot "Test-YXI.ps1") `
        -YxiPath $outYxi `
        -ExpectedName $PackageName `
        -ExpectedToolName $ToolName `
        -ExpectedVersion $Version `
        -ExpectedCategory $CategoryName `
        -ExpectedAuthor $Author
    if ($LASTEXITCODE -ne 0) { throw "Test-YXI.ps1 verification failed." }
}
finally {
    if ($substDrive) {
        & subst $substDrive /D | Out-Null
    }
}
```

---

## 4. `Resources/Test-YXI.ps1`

Copy [scripts/Test-SdkYxiPackage.ps1](../scripts/Test-SdkYxiPackage.ps1) into `Resources/Test-YXI.ps1` (parameterized with `-YxiPath`, `-ExpectedName`, `-ExpectedToolName`, `-ExpectedVersion`, `-ExpectedCategory`, `-ExpectedAuthor`, and optional `-RequireSampleData`).

---

## 5. `.github/workflows/release.yml`

```yaml
name: Release YXI Package

on:
  push:
    tags:
      - "v*"
  workflow_dispatch:
    inputs:
      version:
        description: "Semantic version (e.g. 1.0.0)"
        required: true
        default: "1.0.0"

permissions:
  contents: write

jobs:
  release:
    runs-on: windows-latest
    defaults:
      run:
        shell: pwsh

    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Set up Python 3.13
        uses: actions/setup-python@v5
        with:
          python-version: "3.13"

      - name: Set up Node.js 22
        uses: actions/setup-node@v4
        with:
          node-version: "22"
          cache: "npm"
          cache-dependency-path: "ui/<ToolName>/package-lock.json"

      - name: Install Python build and test dependencies
        run: |
          python -m pip install --upgrade pip
          python -m pip install ayx-python-sdk==2.6.1 ayx-plugin-cli==1.4.0 click==8.1.7 pytest
          python -m pip install -r backend/requirements-thirdparty.txt
          python -m pip install -e backend

      - name: Install UI dependencies
        run: npm ci --prefix .\ui\<ToolName>

      - name: Build and verify YXI package
        run: |
          if ("${{ github.event_name }}" -eq "workflow_dispatch") {
            $version = "${{ inputs.version }}".TrimStart("v")
          } else {
            $version = "${{ github.ref_name }}".TrimStart("v")
          }
          .\Resources\Build-YXI.ps1 -Version $version -PythonPath (Get-Command python).Source
          $yxi = Get-ChildItem -Path . -Filter "*.yxi" | Select-Object -First 1
          if (-not $yxi) { throw "No .yxi package was generated." }
          "YXI_PATH=$($yxi.FullName)" | Out-File -FilePath $env:GITHUB_ENV -Append

      - name: Upload YXI workflow artifact
        uses: actions/upload-artifact@v4
        with:
          name: Alteryx<ToolName>-yxi
          path: "*.yxi"

      - name: Create or update GitHub Release with YXI
        if: startsWith(github.ref, 'refs/tags/v')
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        run: |
          $tag = "${{ github.ref_name }}"
          gh release view $tag *> $null
          if ($LASTEXITCODE -eq 0) {
            gh release upload $tag "$env:YXI_PATH" --clobber
          } else {
            gh release create $tag "$env:YXI_PATH" `
              --title "Alteryx <ToolName> $tag" `
              --generate-notes
          }
```

---

## 6. `.gitattributes`

```text
# Auto detect text files and perform LF normalization
* text=auto
```

---

## 7. `.gitignore`

```text
# Built installers and staging
*.yxi
YXI/
build/
dist/
main.pyz

# Alteryx SDK CLI & tool caches
.ayx_cli.cache/
.tool-temp/

# Python environments & caches
.venv/
__pycache__/
*.py[cod]
*.egg-info/
.pytest_cache/
pytest-cache-files-*/

# Node / UI
node_modules/
.npm-cache/

# Backups & workflow test outputs
*.bak
**/Output/
```

---

## 8. `LICENSE` (MIT)

```text
MIT License

Copyright (c) <Year> <Author>

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## 9. `README.md` Skeleton

````markdown
# Alteryx <ToolName>

One-paragraph overview explaining what **Alteryx <ToolName>** does, the problem it solves, and how it runs inside Alteryx Designer Desktop (AMP Engine).

## Table of Contents <!-- omit in toc -->

1. [Installation](#installation)
2. [Usage](#usage)
   1. [Standalone Mode](#standalone-mode)
   2. [Batch / Connected Mode](#batch--connected-mode)
   3. [Example Workflow](#example-workflow)
3. [Development & Building `.yxi`](#development--building-yxi)
4. [Dependencies](#dependencies)

## Installation

1. Download the latest `Alteryx<ToolName>.yxi` package from the [Releases](https://github.com/<owner>/<repo>/releases) page.
2. Double-click the `.yxi` file to open it with **Alteryx Designer Desktop** (2024.1+ / AMP Engine) and follow the installer prompts.
3. Once installed, **<ToolName>** appears in the **<CategoryName>** tool category.

## Usage

### Standalone Mode

Describe single-item configuration when the optional input anchor is unconnected.

### Batch / Connected Mode

Describe upstream field selection, pass-through column preservation, output columns added, and per-row error isolation.

### Example Workflow

After installing the `.yxi`, click **Open Example** on the **<ToolName>** tool palette card, or open:

**Help > Sample Workflows > Learn one tool at a time > `<CategoryName>` > `<ToolName> Example Workflow`**

## Development & Building `.yxi`

```powershell
# Run Python unit tests
.\.venv\Scripts\python.exe -m pytest .\backend\tests -p no:cacheprovider

# Start UI dev harness
npm start --prefix .\ui\<ToolName>

# Test, build UI, prune site-packages, package, and verify .yxi
pwsh -NoProfile -ExecutionPolicy Bypass -File .\Resources\Build-YXI.ps1 -Version "1.0.0"
```

## Dependencies

- **Runtime**: Alteryx Designer Desktop 2024.1+ / 2026.x with AMP Engine enabled (`ayx-python-sdk==2.6.1` bundled inside the `.yxi`).
- **Build & Packaging**: Python 3.13, `ayx-plugin-cli==1.4.0` (`click==8.1.7`), Node.js 18+ (22 LTS recommended), and PowerShell 7 (`pwsh`) or Windows PowerShell 5.1.
````
