<#
.SYNOPSIS
    Optionally creates or updates the C:\demo NTFS directory junction, applies +S to the junction link, assigns the SHELL32.dll,207 folder icon, and pins it to Quick Access.
.DESCRIPTION
    1. Safely replaces an existing NTFS junction at JunctionPath (refuses to delete a non-reparse regular folder).
    2. Creates a new NTFS directory junction pointing to TargetPath (defaults to the parent demo repository root when run from scripts\).
    3. Immediately runs `attrib +S "<JunctionPath>" /L` so the System attribute is applied to the junction link itself rather than the target folder.
    4. Writes desktop.ini with IconResource=%SystemRoot%\System32\SHELL32.dll,207 and marks desktop.ini Hidden + System so File Explorer displays the custom dashboard icon.
    5. Triggers SHChangeNotify to refresh the icon in File Explorer and pins JunctionPath to Quick Access if not already pinned.
.PARAMETER TargetPath
    Path to the target demo repository root directory. Defaults to the parent directory of this script (Split-Path -Parent $PSScriptRoot).
.PARAMETER JunctionPath
    Path of the NTFS directory junction to create or update (default: C:\demo).
.PARAMETER IconResource
    Windows icon resource string written to desktop.ini (default: %SystemRoot%\System32\SHELL32.dll,207).
.PARAMETER SkipQuickAccess
    Skip pinning JunctionPath to File Explorer Quick Access.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$TargetPath = (Split-Path -Parent $PSScriptRoot),

    [string]$JunctionPath = "C:\demo",

    [string]$IconResource = "%SystemRoot%\System32\SHELL32.dll,207",

    [switch]$SkipQuickAccess
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $TargetPath -PathType Container)) {
    throw "Target directory does not exist: '$TargetPath'"
}
$resolvedTarget = (Resolve-Path -LiteralPath $TargetPath).Path

# 1. Create or safely update the NTFS directory junction
if (Test-Path -LiteralPath $JunctionPath) {
    $existing = Get-Item -LiteralPath $JunctionPath -Force
    $isReparse = ($existing.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0
    if (-not $isReparse) {
        throw "Refusing to overwrite '$JunctionPath' because it is a regular directory/file, not a junction."
    }

    # Clear System/ReadOnly on the junction link itself before removing the reparse point (never deletes target contents)
    attrib -s -r "$JunctionPath" /L | Out-Null
    cmd /c rmdir "`"$JunctionPath`"" | Out-Null
    if (Test-Path -LiteralPath $JunctionPath) {
        throw "Failed to remove existing junction at '$JunctionPath'."
    }
}

$parentDir = Split-Path -Parent $JunctionPath
if ($parentDir -and -not (Test-Path -LiteralPath $parentDir)) {
    New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
}

New-Item -ItemType Junction -Path $JunctionPath -Target $resolvedTarget | Out-Null
# Apply +S to the junction link itself (/L), not the target folder, so Windows Explorer processes desktop.ini on the junction
attrib +S "$JunctionPath" /L | Out-Null
Write-Host "Junction configured: $JunctionPath -> $resolvedTarget (+S applied via /L)" -ForegroundColor Green

# 2. Write desktop.ini with custom SHELL32.dll,207 icon and mark desktop.ini Hidden + System
$desktopIniPath = Join-Path $JunctionPath "desktop.ini"
if (Test-Path -LiteralPath $desktopIniPath) {
    attrib -s -h -r "$desktopIniPath" | Out-Null
}

$desktopIniContent = @"
[.ShellClassInfo]
IconResource=$IconResource
[ViewState]
Mode=
Vid=
FolderType=Generic
"@
Set-Content -LiteralPath $desktopIniPath -Value $desktopIniContent -Encoding ASCII

attrib +s +h "$desktopIniPath" | Out-Null

# Notify Windows Shell to refresh the folder icon immediately
if (-not ("ShellIconRefresh" -as [type])) {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public static class ShellIconRefresh
{
    [DllImport("shell32.dll", CharSet = CharSet.Unicode)]
    public static extern void SHChangeNotify(uint wEventId, uint uFlags, string dwItem1, IntPtr dwItem2);
}
"@
}
# SHCNE_UPDATEDIR = 0x00001000, SHCNF_PATHW = 0x0005
[ShellIconRefresh]::SHChangeNotify(0x00001000, 0x0005, $JunctionPath, [IntPtr]::Zero)
Write-Host "Assigned folder icon: $IconResource" -ForegroundColor Green

# 3. Pin JunctionPath to File Explorer Quick Access (idempotent)
if (-not $SkipQuickAccess) {
    $shell = New-Object -ComObject Shell.Application
    $quickAccess = $shell.Namespace("shell:::{679f85cb-0220-4080-b29b-5540cc05aab6}")
    $alreadyPinned = $false

    if ($quickAccess) {
        foreach ($item in $quickAccess.Items()) {
            if ($item.Path -ieq $JunctionPath) {
                $alreadyPinned = $true
                break
            }
        }
    }

    if ($alreadyPinned) {
        Write-Host "Already pinned to File Explorer Quick Access: $JunctionPath" -ForegroundColor Cyan
    }
    else {
        $folder = $shell.Namespace($JunctionPath)
        if ($folder -and $folder.Self) {
            $folder.Self.InvokeVerb("pintohome")
            Write-Host "Pinned to File Explorer Quick Access: $JunctionPath" -ForegroundColor Green
        }
        else {
            Write-Warning "Could not resolve Shell namespace for '$JunctionPath' to pin to Quick Access."
        }
    }
}
