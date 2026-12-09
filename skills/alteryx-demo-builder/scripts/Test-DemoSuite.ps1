<#
.SYNOPSIS
    Automated pre-delivery audit for an Alteryx Executive Demo repository.
.DESCRIPTION
    Delegates core .yxmd XML, brand, <MetaInfo>, container, comment-truncation, tool-spacing,
    and wire-hygiene checks to alteryx-workflow-builder/scripts/Test-Workflow.ps1, then runs
    demo-suite checks (summary.html HtmlBox, approved .yxi tools, single-page A4 PDF one-pagers,
    .yxwg workflow group, HTML output integrity, EUC messaging guardrail, and 100% relative path
    portability).
.PARAMETER DemoRoot
    Path to the root of the generated demo repository.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$DemoRoot
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path -LiteralPath $DemoRoot).Path
$failures = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]

function Add-Failure([string]$Message) { $failures.Add($Message) }
function Add-Warning([string]$Message) { $warnings.Add($Message) }

$workflowValidator = Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) "alteryx-workflow-builder\scripts\Test-Workflow.ps1"
if (-not (Test-Path -LiteralPath $workflowValidator)) {
    throw "Required workflow validator not found at: $workflowValidator"
}

Write-Host "Auditing Alteryx demo suite at: $root" -ForegroundColor Cyan

# Detect locally installed approved companion .yxi tools
$alteryxToolRoots = @("$env:APPDATA\Alteryx\Tools", "C:\ProgramData\Alteryx\Tools") | Where-Object { Test-Path -LiteralPath $_ }
$installedToolDirs = @()
if ($alteryxToolRoots.Count -gt 0) {
    $installedToolDirs = Get-ChildItem -LiteralPath $alteryxToolRoots -Directory -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name
}
$installedHtmlReport = $installedToolDirs | Where-Object { $_ -match '^HTMLReport_' } | Sort-Object -Descending | Select-Object -First 1
$installedEcbFx      = $installedToolDirs | Where-Object { $_ -match '^ECB_Euro_FX_Reference_Rates_' } | Sort-Object -Descending | Select-Object -First 1
$installedBoeFx      = $installedToolDirs | Where-Object { $_ -match '^BoE_Spot_Rates_' } | Sort-Object -Descending | Select-Object -First 1

# 1. Legacy Brand Color, Hardcoded Path & Messaging Audit across Suite Files
#    (Note: .yxmd legacy colors & hardcoded paths are audited by Test-Workflow.ps1 below to avoid duplicate entries)
$legacyColors = @("#00263E", "#AA9767", "#314C4A", "#ECF2F2")
$textExtensions = @(".yxmd", ".yxtd", ".yxwg", ".html", ".css", ".py", ".ps1", ".md")
$files = Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object { $textExtensions -contains $_.Extension.ToLowerInvariant() }

foreach ($file in $files) {
    $content = Get-Content -LiteralPath $file.FullName -Raw -ErrorAction SilentlyContinue
    if ([string]::IsNullOrEmpty($content)) { continue }
    $relPath = $file.FullName.Substring($root.Length).TrimStart('\')
    $isYxmd  = ($file.Extension.ToLowerInvariant() -eq ".yxmd")

    if (-not $isYxmd) {
        foreach ($hex in $legacyColors) {
            if ($content -match [regex]::Escape($hex)) {
                Add-Failure "[Brand] Legacy color $hex found in $relPath"
            }
        }

        # Hardcoded Windows absolute path check (skip documentation examples of C:\demo)
        $absMatches = [regex]::Matches($content, '(?i)[A-Z]:\\(?:Users|Projects|Work|Repos|Documents|Temp|ProgramData)\\[^\s"''<>]+')
        foreach ($m in $absMatches) {
            Add-Failure "[Portability] Hardcoded absolute path '$($m.Value)' found in $relPath"
        }
    }

    # Messaging guardrail: generated assets must never mention End-User Compute / EUC (skip source context.md)
    if ($relPath -ine "context.md") {
        $eucMatches = [regex]::Matches($content, '(?i)\b(?:end[\s-]+user[\s-]+comput(?:e|ing)|EUC)\b')
        if ($eucMatches.Count -gt 0) {
            Add-Failure "[Messaging] Prohibited term '$($eucMatches[0].Value)' found in $relPath (emphasize Alteryx One governance, automation, and controls instead)"
        }
    }
}

# 2. Workflow (.yxmd) Audit — Core Checks via Test-Workflow.ps1 + Demo-Specific Delta
$workflows = @(Get-ChildItem -LiteralPath $root -Recurse -File -Filter "*.yxmd")
if ($workflows.Count -eq 0) {
    Add-Failure "[Structure] No .yxmd workflows found under $root"
}

foreach ($wf in $workflows) {
    $relPath = $wf.FullName.Substring($root.Length).TrimStart('\')
    $wfDir   = Split-Path -Parent $wf.FullName
    $isOverview = ($wf.Name -match 'Demo Overview\.yxmd$')

    # Delegate core .yxmd checks to alteryx-workflow-builder/scripts/Test-Workflow.ps1
    $wfResult = & $workflowValidator -Path $wf.FullName -SkipBannerCheck:$isOverview -PassThru
    foreach ($f in $wfResult.Failures) { Add-Failure $f }
    foreach ($w in $wfResult.Warnings) { Add-Warning $w }

    # Demo-specific use-case workflow checks (summary.html HtmlBox + approved custom .yxi tools)
    if (-not $isOverview) {
        $rawXml = Get-Content -LiteralPath $wf.FullName -Raw -ErrorAction SilentlyContinue
        if (-not [string]::IsNullOrWhiteSpace($rawXml)) {
            if ($rawXml -notmatch 'width="1200"\s+height="336"') {
                Add-Warning "[Canvas] Expected standalone 1200x336 HtmlBox not matched in $relPath"
            }

            try {
                [xml]$xml = $rawXml
                $usesHtmlReport = ($xml.SelectNodes("//Node[GuiSettings[starts-with(@Plugin,'HTMLReport_')]]").Count -gt 0)
                $wfOutputDir = Join-Path $wfDir "data\output"
                $hasHtmlOutput = (Test-Path -LiteralPath $wfOutputDir) -and (@(Get-ChildItem -LiteralPath $wfOutputDir -File -Filter "*.html" -ErrorAction SilentlyContinue).Count -gt 0)
                if ($installedHtmlReport -and $hasHtmlOutput -and -not $usesHtmlReport) {
                    Add-Failure "[Tools] Approved HTML Report tool ($installedHtmlReport) is installed locally, but $relPath generates HTML output without using it (use HTMLReport in Custom HTML Template mode)"
                }
            }
            catch {
                # XML parse failure already reported by Test-Workflow.ps1
            }

            $usesEcbFx = ($rawXml -match 'ECB_Euro_FX_Reference_Rates_')
            $usesBoeFx = ($rawXml -match 'BoE_Spot_Rates_')
            if (($rawXml -match '(?i)(?:fx[_\s]?rate|exchange[_\s]?rate)') -and -not $usesEcbFx -and -not $usesBoeFx) {
                if ($installedEcbFx -and ($rawXml -match '(?i)\bEUR\b')) {
                    Add-Warning "[Tools] $relPath appears to perform FX conversion with EUR and $installedEcbFx is installed locally — consider using ECB Euro FX Reference Rates.yxmc"
                }
                if ($installedBoeFx -and ($rawXml -match '(?i)\bGBP\b')) {
                    Add-Warning "[Tools] $relPath appears to perform FX conversion with GBP and $installedBoeFx is installed locally — consider using BoE Spot Rates.yxmc"
                }
            }
        }
    }

    # Every workflow (both <Suite> Demo Overview.yxmd and each use-case .yxmd) must have a single-page A4 PDF summary
    $onePagerPath = Join-Path $wfDir ($wf.BaseName + ".pdf")
    if (-not (Test-Path -LiteralPath $onePagerPath)) {
        Add-Failure "[Output] Missing PDF one-pager: $($wf.BaseName).pdf"
    }
    else {
        $pdfBytes = [System.IO.File]::ReadAllBytes($onePagerPath)
        $pdfText = [System.Text.Encoding]::GetEncoding("ISO-8859-1").GetString($pdfBytes)
        $pageCount = [regex]::Matches($pdfText, '/Type\s*/Page(?![sA-Za-z])').Count
        if ($pageCount -ne 1) {
            Add-Failure "[Output] Expected single-page PDF (pages=1) for $($wf.BaseName).pdf, found $pageCount"
        }
    }
}

# 3. Workflow Group (.yxwg) Relative Link Audit
$groups = Get-ChildItem -LiteralPath $root -File -Filter "*.yxwg"
if ($groups.Count -eq 0) {
    Add-Failure "[Structure] Missing root <Suite> Demo.yxwg workflow group"
}
foreach ($grp in $groups) {
    [xml]$gXml = Get-Content -LiteralPath $grp.FullName -Raw
    $docs = $gXml.SelectNodes("//document")
    foreach ($doc in $docs) {
        $f = $doc.GetAttribute("file")
        if ([System.IO.Path]::IsPathRooted($f)) {
            Add-Failure "[Portability] Absolute path '$f' in $($grp.Name)"
        }
        else {
            $resolved = Join-Path $root $f
            if (-not (Test-Path -LiteralPath $resolved)) {
                Add-Failure "[Link] Broken workflow group target '$f' in $($grp.Name)"
            }
        }
    }
}

# 4. HTML Audits (overview.html, summary.html, and generated HTML reports)
$htmlFiles = Get-ChildItem -LiteralPath $root -Recurse -File -Filter "*.html"
foreach ($html in $htmlFiles) {
    $relPath = $html.FullName.Substring($root.Length).TrimStart('\')
    $content = Get-Content -LiteralPath $html.FullName -Raw
    $htmlDir = Split-Path -Parent $html.FullName

    # Check data-rel links resolve
    $relMatches = [regex]::Matches($content, 'data-rel="([^"]+)"')
    foreach ($m in $relMatches) {
        $targetRel = $m.Groups[1].Value
        $resolved = [System.IO.Path]::GetFullPath((Join-Path $htmlDir $targetRel))
        if (-not (Test-Path -LiteralPath $resolved)) {
            Add-Failure "[Link] Broken data-rel='$targetRel' in $relPath"
        }
    }

    # Generated output HTML reports must have zero {{...}} placeholders and zero external CDN links
    if ($relPath -match 'data\\output\\') {
        $placeholders = [regex]::Matches($content, '\{\{[A-Za-z0-9_]+\}\}')
        if ($placeholders.Count -gt 0) {
            Add-Failure "[Output] Unresolved template placeholder '$($placeholders[0].Value)' in $relPath"
        }
        if ($content -match '(?i)<(?:script|link)\b[^>]+(?:src|href)="https?://') {
            Add-Failure "[Offline] External CDN dependency detected in $relPath"
        }
    }
}

# 5. Summary Report
Write-Host ""
if ($warnings.Count -gt 0) {
    Write-Host "WARNINGS ($($warnings.Count)):" -ForegroundColor Yellow
    foreach ($w in $warnings) { Write-Host "  - $w" -ForegroundColor Yellow }
}

if ($failures.Count -gt 0) {
    Write-Host "FAILURES ($($failures.Count)):" -ForegroundColor Red
    foreach ($f in $failures) { Write-Host "  - $f" -ForegroundColor Red }
    exit 1
}

Write-Host "ALL AUTOMATED AUDIT CHECKS PASSED (0 failures, $($warnings.Count) warnings)." -ForegroundColor Green
exit 0
