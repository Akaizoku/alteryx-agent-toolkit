# Macro Package Templates

Standard local packaging templates for `alteryx-macro-packager`. Replace `<Name>`, `<Macro Name>`, `<Author>`, `<CategoryName>`, `<Description>`, and `<Version>` with the target macro values.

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

## 2. Optional Local `README.md` Skeleton

````markdown
# Alteryx <Name> Macro

One-paragraph overview explaining what the **<Name>** macro does, the problem it solves, and where it fits in an Alteryx Designer workflow.

## Installation

1. Double-click the built `<Name>.yxi` file to open it with **Alteryx Designer Desktop** and follow the installer prompts.
2. Once installed, the **<Name>** tool appears in the **<CategoryName>** tool category.

## Usage

### Configuration

- **Inputs**: Describe the input anchor (and whether it is optional or schema-agnostic).
- **Prerequisites**: List any required parent-workflow settings (for example, enabling **Cancel Running Workflow on Error** in Runtime settings).

Configure the macro under the **Parameters** tab:

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `<Parameter 1>` | `<Type>` | `<Default>` | `<Clear description>` |

### Example

After installing the `.yxi`, click **Open Example** on the **<Name>** tool palette card, or open the bundled sample workflow from Alteryx Designer:

**Help > Sample Workflows > Learn one tool at a time > `<CategoryName>` > `<Name> Example Workflow`**

## Dependencies

- **Runtime**: None (uses native Alteryx Designer Desktop tools only).
- **Packaging**: [PSAYX](https://www.powershellgallery.com/packages/PSAYX) PowerShell module (PowerShell 7 / `pwsh`) to rebuild the `.yxi` installer via `Resources/Build-YXI.ps1`.
````
