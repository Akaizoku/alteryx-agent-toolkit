<#
.SYNOPSIS
    Registers or removes the per-user alteryx-chrome: custom URI protocol handler (no admin rights required).
.DESCRIPTION
    Writes HKCU\Software\Classes\alteryx-chrome pointing to scripts\OpenInChrome.exe in the same directory
    and sets HKCU\Software\Microsoft\Internet Explorer\ProtocolExecute\alteryx-chrome\WarnOnOpen = 0 so
    Alteryx Designer Explorer Boxes open external reports, Excel packs, and workflow tabs silently.
.PARAMETER Uninstall
    Removes the per-user alteryx-chrome: registry keys.
#>
[CmdletBinding()]
param(
    [switch]$Uninstall
)

$ErrorActionPreference = "Stop"

$protocolKey = "HKCU:\Software\Classes\alteryx-chrome"
$iePolicyKey = "HKCU:\Software\Microsoft\Internet Explorer\ProtocolExecute\alteryx-chrome"

if ($Uninstall) {
    foreach ($key in @($protocolKey, $iePolicyKey)) {
        if (Test-Path -LiteralPath $key) {
            Remove-Item -LiteralPath $key -Recurse -Force
            Write-Host "Removed $key" -ForegroundColor Yellow
        }
    }
    Write-Host "alteryx-chrome: protocol unregistered." -ForegroundColor Green
    exit 0
}

$exePath = Join-Path $PSScriptRoot "OpenInChrome.exe"
if (-not (Test-Path -LiteralPath $exePath)) {
    throw "OpenInChrome.exe not found at '$exePath'. Build it first with Build-OpenInChrome.ps1."
}

New-Item -Path "$protocolKey\shell\open\command" -Force | Out-Null
Set-ItemProperty -Path $protocolKey -Name "(Default)" -Value "URL:Alteryx Chrome Launcher"
Set-ItemProperty -Path $protocolKey -Name "URL Protocol" -Value ""
Set-ItemProperty -Path "$protocolKey\shell\open\command" -Name "(Default)" -Value "`"$exePath`" `"%1`""

New-Item -Path $iePolicyKey -Force | Out-Null
New-ItemProperty -Path $iePolicyKey -Name "WarnOnOpen" -PropertyType DWord -Value 0 -Force | Out-Null

Write-Host "Registered alteryx-chrome: -> $exePath (HKCU, zero warning prompt)." -ForegroundColor Green
