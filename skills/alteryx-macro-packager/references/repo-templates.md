# Macro Repository Templates

Standard file templates for `alteryx-macro-packager`. Replace `<Name>`, `<Macro Name>`, `<macro-slug>`, `<Author>`, `<Year>`, `<CategoryName>`, `<Description>`, `<Version>`, `<owner>`, and `<repo>` with the target macro values.

## 1. `Resources/Build-YXI.ps1`

```powershell
param (
    [Parameter(Mandatory = $false)]
    [string]$Version = "1.0.0"
)

Import-Module -Name "PSAYX"

$Name             = "<Name>"
$Author           = "<Author>"
$CategoryName     = "Laboratory"
$Description      = "<Macro description>"
$Icon             = "icon.png"
$CompressionLevel = "Optimal"

$Root    = Split-Path -Parent $PSScriptRoot
$Package = Join-Path -Path $Root -ChildPath "YXI"
$Icon    = Join-Path -Path $Root -ChildPath "Resources\$Icon"
New-Item -Path $Package -ItemType "Directory" -Force | Out-Null

$ExcludeDirs  = @(".git", "Resources", "YXI")
$ExcludeExact = @("LICENSE")
$ExcludeLike  = @("*.bak", ".git*", "*.yxi", "*.md")

Get-ChildItem -Path $Root -Force |
  Where-Object {
    $ItemName = $PSItem.Name
    $ItemName -notin $ExcludeDirs -and
    $ItemName -notin $ExcludeExact -and
    -not ($ExcludeLike | Where-Object { $ItemName -like $PSItem })
  } |
  Copy-Item -Destination $Package -Recurse -Force

Copy-Item -Path $Icon -Destination "$Package\icon.png" -Force

$SampleFolder = Join-Path -Path $Package -ChildPath "Samples"
if (Test-Path -Path $SampleFolder) {
    foreach ($Language in @("de", "es", "fr", "it", "ja", "pt", "xx", "zh")) {
        if (-not (Test-Path -Path "$SampleFolder\$Language")) {
            Copy-Item -Path "$SampleFolder\en" -Destination "$SampleFolder\$Language" -Recurse -Force
        }
    }
}

$Path = Resolve-Path -Path $Package
New-AlteryxPackage -Path $Path -Name $Name -Author $Author -Version $Version `
  -CategoryName $CategoryName -Description $Description -Icon "icon.png" `
  -CompressionLevel $CompressionLevel -Unattended

Remove-Item -Path $Path -Recurse -Force
$GitDirectory = Join-Path -Path $Root -ChildPath ".git"
Get-ChildItem -Path $Root -Filter "*.bak" -File -Recurse -Force |
  Where-Object { $PSItem.FullName -notlike "${GitDirectory}*" } |
  ForEach-Object { Remove-Item -LiteralPath $PSItem.FullName -Force -ErrorAction Stop }
```

## 2. `.github/workflows/release.yml`

```yaml
name: Release YXI Package

on:
  push:
    tags:
      - "v*"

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

      - name: Install PSAYX module
        run: |
          Install-Module -Name PSAYX -Repository PSGallery -Force -Scope CurrentUser

      - name: Build YXI package
        run: |
          $tag = "${{ github.ref_name }}"
          $version = $tag.TrimStart("v")
          .\Resources\Build-YXI.ps1 -Version $version
          $yxi = Get-ChildItem -Path . -Filter "*.yxi" | Select-Object -First 1
          if (-not $yxi) {
            throw "No .yxi package was generated."
          }
          "YXI_PATH=$($yxi.FullName)" | Out-File -FilePath $env:GITHUB_ENV -Append

      - name: Create or update GitHub Release with YXI
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        run: |
          $tag = "${{ github.ref_name }}"
          gh release view $tag *> $null
          if ($LASTEXITCODE -eq 0) {
            gh release upload $tag "$env:YXI_PATH" --clobber
          } else {
            gh release create $tag "$env:YXI_PATH" `
              --title "<Name> $tag" `
              --generate-notes
          }
```

## 3. `.gitattributes`

```text
# Auto detect text files and perform LF normalization
* text=auto
```

## 4. `.gitignore`

```text
# Backup files
*.bak

# Test output directory
**/Output/

# YXI file
*.yxi
```

## 5. `LICENSE` (MIT)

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

## 6. `README.md` Skeleton

````markdown
# Alteryx <Name> Macro

One-paragraph overview explaining what the **<Name>** macro does, the problem it solves, and where it fits in an Alteryx Designer workflow.

![Macro Process](Resources/Macro.png)

## Table of Contents <!-- omit in toc -->

1. [Installation](#installation)
2. [Usage](#usage)
   1. [Configuration](#configuration)
   2. [Example](#example)
3. [Dependencies](#dependencies)

## Installation

1. Download the latest `.yxi` package from the [Releases](https://github.com/<owner>/<repo>/releases) page.
2. Double-click the `.yxi` file to open it with **Alteryx Designer Desktop** and follow the installer prompts.
3. Once installed, the **<Name>** tool appears in the **<CategoryName>** tool category.

![Macro Installation](Resources/Installation.png)

## Usage

### Configuration

- **Inputs**: Describe the input anchor (and whether it is optional or schema-agnostic).
- **Prerequisites**: List any required parent-workflow settings (for example, enabling **Cancel Running Workflow on Error** in Runtime settings).

Configure the macro under the **Parameters** tab:

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `<Parameter 1>` | `<Type>` | `<Default>` | `<Clear description>` |

![Macro Configuration](Resources/Configuration.png)

### Example

After installing the `.yxi`, click **Open Example** on the **<Name>** tool palette card, or open the bundled sample workflow from Alteryx Designer:

**Help > Sample Workflows > Learn one tool at a time > `<CategoryName>` > `<Name> Example Workflow`**

![Macro Example](Resources/Example.png)

## Dependencies

- **Runtime**: None (uses native Alteryx Designer Desktop tools only — list any additional runtime dependencies if applicable).
- **Packaging**: [PSAYX](https://www.powershellgallery.com/packages/PSAYX) PowerShell module (PowerShell 7 / `pwsh`) to rebuild the `.yxi` installer via `Resources/Build-YXI.ps1`.
````
