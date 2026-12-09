<#
.SYNOPSIS
    Optional manual setup script for an Alteryx Demo repository.
.DESCRIPTION
    Run this script manually to configure your local Windows environment for presenting the demo:
    1. Registers the per-user alteryx-chrome: URI protocol handler (via Register-AlteryxChromeProtocol.ps1).
    2. Creates or updates the C:\demo NTFS directory junction pointing to this demo repository root,
       runs `attrib +S C:\demo /L` to apply the System attribute to the junction link itself,
       applies the custom %SystemRoot%\System32\SHELL32.dll,207 folder icon via desktop.ini,
       and pins C:\demo to File Explorer Quick Access (via Set-DemoJunction.ps1).
.PARAMETER JunctionPath
    Path of the NTFS directory junction to create or update (default: C:\demo).
.PARAMETER IconResource
    Windows icon resource string written to desktop.ini (default: %SystemRoot%\System32\SHELL32.dll,207).
.PARAMETER SkipProtocol
    Skip registering the per-user alteryx-chrome: URI protocol handler.
.PARAMETER SkipJunction
    Skip creating the C:\demo NTFS junction, custom folder icon, and Quick Access pin.
.PARAMETER SkipQuickAccess
    Skip pinning JunctionPath to File Explorer Quick Access.
#>
[CmdletBinding()]
param(
    [string]$JunctionPath = "C:\demo",

    [string]$IconResource = "%SystemRoot%\System32\SHELL32.dll,207",

    [switch]$SkipProtocol,

    [switch]$SkipJunction,

    [switch]$SkipQuickAccess
)

$ErrorActionPreference = "Stop"
$demoRoot = Split-Path -Parent $PSScriptRoot

Write-Host "Setting up Alteryx demo environment for: $demoRoot" -ForegroundColor Cyan

# 1. Register per-user alteryx-chrome: URI protocol handler
if (-not $SkipProtocol) {
    $registerScript = Join-Path $PSScriptRoot "Register-AlteryxChromeProtocol.ps1"
    if (-not (Test-Path -LiteralPath $registerScript)) {
        throw "Required script not found: '$registerScript'"
    }
    & $registerScript
}

# 2. Create/update C:\demo NTFS directory junction, apply attrib +S /L, custom SHELL32.dll,207 icon, and Quick Access pin
if (-not $SkipJunction) {
    $junctionScript = Join-Path $PSScriptRoot "Set-DemoJunction.ps1"
    if (-not (Test-Path -LiteralPath $junctionScript)) {
        throw "Required script not found: '$junctionScript'"
    }
    $junctionParams = @{
        TargetPath   = $demoRoot
        JunctionPath = $JunctionPath
        IconResource = $IconResource
    }
    if ($SkipQuickAccess) {
        $junctionParams["SkipQuickAccess"] = $true
    }
    & $junctionScript @junctionParams
}

Write-Host "Demo environment setup complete." -ForegroundColor Green
