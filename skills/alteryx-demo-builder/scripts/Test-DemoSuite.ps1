<#
.SYNOPSIS
    Automated pre-delivery audit for an Alteryx Executive Demo repository.
.DESCRIPTION
    Verifies Alteryx Brand Guidelines compliance, workflow XML standards, HTML5 output integrity,
    and 100% relative path portability across a generated demo suite.
.PARAMETER DemoRoot
    Path to the root of the generated demo repository.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$DemoRoot
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing
$root = (Resolve-Path -LiteralPath $DemoRoot).Path
$failures = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]

function Add-Failure([string]$Message) { $failures.Add($Message) }
function Add-Warning([string]$Message) { $warnings.Add($Message) }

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

# 1. Legacy Brand Color Audit
$legacyColors = @("#00263E", "#AA9767", "#314C4A", "#ECF2F2")
$textExtensions = @(".yxmd", ".yxtd", ".yxwg", ".html", ".css", ".py", ".ps1", ".md")
$files = Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object { $textExtensions -contains $_.Extension.ToLowerInvariant() }

foreach ($file in $files) {
    $content = Get-Content -LiteralPath $file.FullName -Raw -ErrorAction SilentlyContinue
    if ([string]::IsNullOrEmpty($content)) { continue }
    $relPath = $file.FullName.Substring($root.Length).TrimStart('\')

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

    # Messaging guardrail: generated assets must never mention End-User Compute / EUC (skip source context.md)
    if ($relPath -ine "context.md") {
        $eucMatches = [regex]::Matches($content, '(?i)\b(?:end[\s-]+user[\s-]+comput(?:e|ing)|EUC)\b')
        if ($eucMatches.Count -gt 0) {
            Add-Failure "[Messaging] Prohibited term '$($eucMatches[0].Value)' found in $relPath (emphasize Alteryx One governance, automation, and controls instead)"
        }
    }
}

# 2. Workflow (.yxmd) XML Standards & <MetaInfo> Audit
$workflows = Get-ChildItem -LiteralPath $root -Recurse -File -Filter "*.yxmd"
if ($workflows.Count -eq 0) {
    Add-Failure "[Structure] No .yxmd workflows found under $root"
}

foreach ($wf in $workflows) {
    $relPath = $wf.FullName.Substring($root.Length).TrimStart('\')
    try {
        [xml]$xml = Get-Content -LiteralPath $wf.FullName -Raw
    }
    catch {
        Add-Failure "[XML] Failed to parse $relPath : $_"
        continue
    }

    $meta = $xml.AlteryxDocument.Properties.MetaInfo
    if ($null -eq $meta) {
        Add-Failure "[MetaInfo] Missing <MetaInfo> in $relPath"
    }
    else {
        foreach ($field in @("Name", "Description", "CategoryName", "SearchTags", "Author", "Company", "Copyright")) {
            $val = $meta.$field
            if ([string]::IsNullOrWhiteSpace([string]$val)) {
                Add-Failure "[MetaInfo] Empty <$field> in $relPath"
            }
        }
        if ($meta.NameIsFileName.value -ne "False") {
            Add-Failure "[MetaInfo] NameIsFileName must be False in $relPath"
        }
    }

    # Check relative <File> and <URL> references
    $wfDir = Split-Path -Parent $wf.FullName
    $urlNodes = $xml.SelectNodes("//URL")
    foreach ($u in $urlNodes) {
        $uVal = [string]$u.InnerText
        if ($uVal -match '^\.\\') {
            $resolved = Join-Path $wfDir $uVal
            if (-not (Test-Path -LiteralPath $resolved)) {
                Add-Failure "[Link] Broken HtmlBox URL '$uVal' in $relPath"
            }
        }
    }

    # Use-case workflows (not Overview) must have 1200x60 borderless banner, 1200x336 HtmlBox, and compliant canvas layout
    if ($wf.Name -notmatch 'Demo Overview\.yxmd$') {
        $rawXml = Get-Content -LiteralPath $wf.FullName -Raw
        if ($rawXml -notmatch 'width="1200"\s+height="60"') {
            Add-Warning "[Canvas] Expected 1200x60 banner not matched in $relPath"
        }
        if ($rawXml -notmatch 'width="1200"\s+height="336"') {
            Add-Warning "[Canvas] Expected standalone 1200x336 HtmlBox not matched in $relPath"
        }

        # Enforce minimum 5-grid-space (60px) clear gap between standard tools (>= 120px pitch)
        # and minimum 9-grid-space (108px) clear gap between Interface tools (>= 168px pitch) on 12px grid
        $layoutPlugins = @(
            "AlteryxGuiToolkit.TextBox.TextBox",
            "AlteryxGuiToolkit.HtmlBox.HtmlBox",
            "AlteryxGuiToolkit.ToolContainer.ToolContainer",
            "AlteryxGuiToolkit.ControlContainer.ControlContainer"
        )
        $toolPositions = New-Object System.Collections.Generic.List[PSCustomObject]
        foreach ($node in $xml.SelectNodes("//Node")) {
            $gui = $node.GuiSettings
            if ($null -eq $gui -or $null -eq $gui.Position) { continue }
            $plugin = [string]$gui.GetAttribute("Plugin")
            if ($layoutPlugins -contains $plugin) { continue }
            $isInterface = (
                $plugin -like "AlteryxGuiToolkit.Questions.*" -or
                $plugin -like "AlteryxGuiToolkit.Action.*" -or
                $plugin -like "AlteryxGuiToolkit.Condition.*" -or
                $plugin -like "AlteryxGuiToolkit.ErrorMessage.*"
            )
            $pos = $gui.Position
            if (-not $isInterface -and ($pos.HasAttribute("width") -or $pos.HasAttribute("height"))) { continue }
            $xVal = 0; $yVal = 0
            if ([int]::TryParse($pos.GetAttribute("x"), [ref]$xVal) -and [int]::TryParse($pos.GetAttribute("y"), [ref]$yVal)) {
                $toolPositions.Add([PSCustomObject]@{
                    ToolID      = $node.GetAttribute("ToolID")
                    X           = $xVal
                    Y           = $yVal
                    IsInterface = $isInterface
                })
            }
        }
        for ($i = 0; $i -lt $toolPositions.Count; $i++) {
            for ($j = $i + 1; $j -lt $toolPositions.Count; $j++) {
                $a = $toolPositions[$i]
                $b = $toolPositions[$j]
                $dx = [Math]::Abs($a.X - $b.X)
                $dy = [Math]::Abs($a.Y - $b.Y)
                $minPitch = if ($a.IsInterface -and $b.IsInterface) { 168 } else { 120 }
                $gapLabel = if ($a.IsInterface -and $b.IsInterface) { "168px pitch / 9-grid-space gap for Interface tools" } else { "120px pitch / 5-grid-space gap" }
                if ([Math]::Max($dx, $dy) -lt $minPitch) {
                    Add-Failure "[Canvas] Tool spacing violation in $relPath : ToolID $($a.ToolID) ($($a.X),$($a.Y)) and ToolID $($b.ToolID) ($($b.X),$($b.Y)) have pitch dx=$dx, dy=$dy (minimum $gapLabel required)"
                }
            }
        }

        # Enforce Shape = None (shape="3") on every TextBox comment in the workflow
        foreach ($tb in $xml.SelectNodes("//Node[GuiSettings/@Plugin='AlteryxGuiToolkit.TextBox.TextBox']")) {
            $shapeNode = $tb.Properties.Configuration.Shape
            $shapeVal  = if ($shapeNode) { [string]$shapeNode.GetAttribute("shape") } else { "" }
            if ($shapeVal -ne "3") {
                Add-Failure "[Canvas] TextBox ToolID $($tb.GetAttribute('ToolID')) in $relPath must have <Shape shape=`"3`" /> (None), found '$shapeVal'"
            }
        }

        # Audit container comment TextBoxes for text truncation, vertical clearance, and uniform top/bottom alignment
        $measureBmp = [System.Drawing.Bitmap]::new(1, 1)
        $measureG   = [System.Drawing.Graphics]::FromImage($measureBmp)
        $installedFonts = [System.Drawing.Text.InstalledFontCollection]::new().Families | Select-Object -ExpandProperty Name
        $containerExtents = New-Object System.Collections.Generic.List[PSCustomObject]
        try {
            $containers = $xml.SelectNodes("//Node[GuiSettings/@Plugin='AlteryxGuiToolkit.ToolContainer.ToolContainer']")
            foreach ($ctr in $containers) {
                $ctrCaption = [string]$ctr.Properties.Configuration.Caption
                $ctrPos     = $ctr.GuiSettings.Position
                $ctrX = 0; $ctrY = 0; $ctrW = 0; $ctrH = 0
                [int]::TryParse($ctrPos.GetAttribute("x"), [ref]$ctrX) | Out-Null
                [int]::TryParse($ctrPos.GetAttribute("y"), [ref]$ctrY) | Out-Null
                [int]::TryParse($ctrPos.GetAttribute("width"), [ref]$ctrW) | Out-Null
                [int]::TryParse($ctrPos.GetAttribute("height"), [ref]$ctrH) | Out-Null
                $ctrMargin = 24
                $styleNode = $ctr.Properties.Configuration.Style
                if ($styleNode -and $styleNode.HasAttribute("Margin")) {
                    [int]::TryParse($styleNode.GetAttribute("Margin"), [ref]$ctrMargin) | Out-Null
                }

                $childNodes = $ctr.SelectNodes("./ChildNodes/Node")
                if ($null -eq $childNodes -or $childNodes.Count -eq 0) { continue }

                $ctrComments   = New-Object System.Collections.Generic.List[PSCustomObject]
                $ctrTools      = New-Object System.Collections.Generic.List[PSCustomObject]
                $minChildX     = [int]::MaxValue
                $maxChildRight = [int]::MinValue
                $minChildY     = [int]::MaxValue
                $maxChildBot   = [int]::MinValue

                foreach ($ch in $childNodes) {
                    $cGui = $ch.GuiSettings
                    if ($null -eq $cGui -or $null -eq $cGui.Position) { continue }
                    $cPlugin = [string]$cGui.GetAttribute("Plugin")
                    $cPos    = $cGui.Position

                    $chX = 0
                    if ([int]::TryParse($cPos.GetAttribute("x"), [ref]$chX)) {
                        if ($chX -lt $minChildX) { $minChildX = $chX }
                        $chW = 60
                        if ($cPos.HasAttribute("width")) { [int]::TryParse($cPos.GetAttribute("width"), [ref]$chW) | Out-Null }
                        if (($chX + $chW) -gt $maxChildRight) { $maxChildRight = $chX + $chW }
                    }

                    $chY = 0
                    if ([int]::TryParse($cPos.GetAttribute("y"), [ref]$chY)) {
                        if ($chY -lt $minChildY) { $minChildY = $chY }
                        $chH = 60
                        if ($cPos.HasAttribute("height")) { [int]::TryParse($cPos.GetAttribute("height"), [ref]$chH) | Out-Null }
                        if (($chY + $chH) -gt $maxChildBot) { $maxChildBot = $chY + $chH }
                    }

                    if ($cPlugin -eq "AlteryxGuiToolkit.TextBox.TextBox") {
                        $txtNode = $ch.Properties.Configuration.SelectSingleNode("Text")
                        $txt = if ($txtNode) { [string]$txtNode.InnerText } else { "" }
                        if ([string]::IsNullOrWhiteSpace($txt)) {
                            if ($txt.Length -eq 0) {
                                Add-Failure "[Canvas] Empty spacer TextBox (ToolID $($ch.GetAttribute('ToolID')) in '$ctrCaption', $relPath): must contain a whitespace character (' ') because Alteryx does not allow empty comment text"
                            }
                            $spW = 0; $spH = 0
                            if ([int]::TryParse($cPos.GetAttribute("width"), [ref]$spW) -and
                                [int]::TryParse($cPos.GetAttribute("height"), [ref]$spH)) {
                                if ($spW -lt 12 -or $spH -lt 12) {
                                    Add-Failure "[Canvas] Undersized spacer TextBox (ToolID $($ch.GetAttribute('ToolID')) in '$ctrCaption', $relPath): ${spW}x${spH}px (< 12x12px / 1x1 grid space minimum so users can select and move it)"
                                }
                            }
                            continue
                        }
                        $tbX = 0; $tbY = 0; $tbW = 0; $tbH = 0
                        if ([int]::TryParse($cPos.GetAttribute("x"), [ref]$tbX) -and
                            [int]::TryParse($cPos.GetAttribute("y"), [ref]$tbY) -and
                            [int]::TryParse($cPos.GetAttribute("width"), [ref]$tbW) -and
                            [int]::TryParse($cPos.GetAttribute("height"), [ref]$tbH)) {

                            if ($txt.Trim().Length -gt 20 -and $tbW -lt 180) {
                                Add-Failure "[Canvas] Narrow container comment TextBox (ToolID $($ch.GetAttribute('ToolID')) in '$ctrCaption', $relPath): width=${tbW}px (< 180px minimum; causes heavy wrapping/truncation)"
                            }

                            $fontNode  = $ch.Properties.Configuration.Font
                            $fontName  = if ($fontNode -and $fontNode.name -and ($installedFonts -contains $fontNode.name)) { $fontNode.name } else { "Arial" }
                            $fontSize  = 9.0
                            if ($fontNode -and $fontNode.size) { [double]::TryParse($fontNode.size, [ref]$fontSize) | Out-Null }
                            $fontStyle = [System.Drawing.FontStyle]::Regular
                            if ($fontNode -and $fontNode.style -eq "1") { $fontStyle = [System.Drawing.FontStyle]::Bold }

                            $fObj = [System.Drawing.Font]::new($fontName, [float]$fontSize, $fontStyle, [System.Drawing.GraphicsUnit]::Point)
                            try {
                                $wrapW = [int][Math]::Max(40, $tbW - 10)
                                $sz    = $measureG.MeasureString($txt.Trim(), $fObj, $wrapW)
                                $reqH  = [int][Math]::Ceiling($sz.Height * 1.15 + 8)
                                if ($tbH -lt $reqH) {
                                    Add-Failure "[Canvas] Truncated container comment TextBox (ToolID $($ch.GetAttribute('ToolID')) in '$ctrCaption', $relPath): height=${tbH}px < required ${reqH}px for wrapped text at width=${tbW}px"
                                }
                            }
                            finally {
                                $fObj.Dispose()
                            }

                            $ctrComments.Add([PSCustomObject]@{
                                ToolID = $ch.GetAttribute("ToolID")
                                X = $tbX; Y = $tbY; W = $tbW; H = $tbH
                            })
                        }
                    }
                    elseif ($cPlugin -notlike "AlteryxGuiToolkit.*" -and -not $cPos.HasAttribute("width") -and -not $cPos.HasAttribute("height")) {
                        $tX = 0; $tY = 0
                        if ([int]::TryParse($cPos.GetAttribute("x"), [ref]$tX) -and [int]::TryParse($cPos.GetAttribute("y"), [ref]$tY)) {
                            $ctrTools.Add([PSCustomObject]@{
                                ToolID = $ch.GetAttribute("ToolID")
                                X = $tX; Y = $tY
                            })
                        }
                    }
                }

                if ($minChildY -ne [int]::MaxValue -and $minChildX -ne [int]::MaxValue) {
                    $containerExtents.Add([PSCustomObject]@{
                        ToolID      = $ctr.GetAttribute("ToolID")
                        Caption     = $ctrCaption
                        ParentNode  = $ctr.ParentNode
                        XmlLeft     = $ctrX
                        XmlRight    = $ctrX + $ctrW
                        CtrTop      = $ctrY
                        CtrBottom   = $ctrY + $ctrH
                        EffLeft     = $minChildX - $ctrMargin
                        EffRight    = $maxChildRight + $ctrMargin
                        EffTop      = $minChildY - $ctrMargin - 24
                        EffBottom   = $maxChildBot + $ctrMargin
                        ChildTop    = $minChildY
                        ChildBottom = $maxChildBot
                    })
                }

                foreach ($cm in $ctrComments) {
                    foreach ($tl in $ctrTools) {
                        $horizOverlap = ($tl.X -lt ($cm.X + $cm.W)) -and (($tl.X + 60) -gt $cm.X)
                        if ($horizOverlap -and $tl.Y -ge $cm.Y -and $tl.Y -lt ($cm.Y + $cm.H + 12)) {
                            Add-Failure "[Canvas] Container comment overlap in '$ctrCaption' ($relPath): comment TextBox ToolID $($cm.ToolID) (bottom=$($cm.Y + $cm.H)) overlaps/crowds ToolID $($tl.ToolID) (y=$($tl.Y))"
                        }
                    }
                }
            }

            if ($containerExtents.Count -gt 1) {
                $ref = $containerExtents[0]
                foreach ($ce in $containerExtents) {
                    if ($ce.CtrTop -ne $ref.CtrTop) {
                        Add-Failure "[Canvas] Stage container top mismatch in $relPath : '$($ce.Caption)' y=$($ce.CtrTop) != '$($ref.Caption)' y=$($ref.CtrTop)"
                    }
                    if ($ce.ChildTop -ne $ref.ChildTop) {
                        Add-Failure "[Canvas] Stage container child top mismatch in $relPath : '$($ce.Caption)' minChildY=$($ce.ChildTop) != '$($ref.Caption)' minChildY=$($ref.ChildTop) (use 12x12 / 1-grid-space whitespace spacer TextBox to align)"
                    }
                    if ([Math]::Abs($ce.ChildBottom - $ref.ChildBottom) -gt 4) {
                        Add-Failure "[Canvas] Stage container bottom mismatch in $relPath : '$($ce.Caption)' maxChildBottom=$($ce.ChildBottom) != '$($ref.Caption)' maxChildBottom=$($ref.ChildBottom) (use 12x12 / 1-grid-space whitespace spacer TextBox to align)"
                    }
                }

                # Enforce minimum 2-grid-space (24px) clear gap between sibling ToolContainers (both XML and child-derived bounds)
                for ($i = 0; $i -lt $containerExtents.Count; $i++) {
                    for ($j = $i + 1; $j -lt $containerExtents.Count; $j++) {
                        $a = $containerExtents[$i]
                        $b = $containerExtents[$j]
                        if (-not [object]::ReferenceEquals($a.ParentNode, $b.ParentNode)) { continue }

                        $xmlHorizGap = [Math]::Max($b.XmlLeft - $a.XmlRight, $a.XmlLeft - $b.XmlRight)
                        $xmlVertGap  = [Math]::Max($b.CtrTop - $a.CtrBottom, $a.CtrTop - $b.CtrBottom)
                        $xmlSep      = [Math]::Max($xmlHorizGap, $xmlVertGap)
                        if ($xmlSep -lt 24) {
                            Add-Failure "[Canvas] Container spacing violation in $relPath : '$($a.Caption)' (ToolID $($a.ToolID)) and '$($b.Caption)' (ToolID $($b.ToolID)) have XML gap=${xmlSep}px (< 24px / 2 grid spaces required to prevent overlap)"
                        }

                        $effHorizGap = [Math]::Max($b.EffLeft - $a.EffRight, $a.EffLeft - $b.EffRight)
                        $effVertGap  = [Math]::Max($b.EffTop - $a.EffBottom, $a.EffTop - $b.EffBottom)
                        $effSep      = [Math]::Max($effHorizGap, $effVertGap)
                        if ($effSep -lt 24 -and $xmlSep -ge 24) {
                            Add-Failure "[Canvas] Container child-derived spacing violation in $relPath : '$($a.Caption)' (ToolID $($a.ToolID)) and '$($b.Caption)' (ToolID $($b.ToolID)) expand around children+Margin to gap=${effSep}px (< 24px / 2 grid spaces required to prevent overlap)"
                        }
                    }
                }
            }
        }
        finally {
            $measureG.Dispose()
            $measureBmp.Dispose()
        }

        # Enforce no backward visible connections (destination.x < origin.x must be Wireless="True")
        $nodeXById = @{}
        foreach ($node in $xml.SelectNodes("//Node")) {
            $tid = $node.GetAttribute("ToolID")
            $pos = $node.GuiSettings.Position
            if ($tid -and $pos) {
                $nx = 0
                if ([int]::TryParse($pos.GetAttribute("x"), [ref]$nx)) {
                    $nodeXById[$tid] = $nx
                }
            }
        }
        foreach ($conn in $xml.SelectNodes("//Connections/Connection")) {
            if ($conn.GetAttribute("Wireless") -eq "True") { continue }
            $origId = if ($conn.Origin) { $conn.Origin.GetAttribute("ToolID") } else { "" }
            $destId = if ($conn.Destination) { $conn.Destination.GetAttribute("ToolID") } else { "" }
            if ($nodeXById.ContainsKey($origId) -and $nodeXById.ContainsKey($destId)) {
                $ox = $nodeXById[$origId]
                $dx = $nodeXById[$destId]
                if ($dx -lt $ox) {
                    Add-Failure "[Canvas] Backward wired connection in $relPath : ToolID $origId (x=$ox) -> ToolID $destId (x=$dx) goes backward; re-layout left-to-right or set Wireless=`"True`""
                }
            }
        }
        # Enforce approved companion .yxi tools when installed locally
        $usesHtmlReport = ($xml.SelectNodes("//Node[GuiSettings[starts-with(@Plugin,'HTMLReport_')]]").Count -gt 0)
        $wfOutputDir = Join-Path $wfDir "data\output"
        $hasHtmlOutput = (Test-Path -LiteralPath $wfOutputDir) -and (@(Get-ChildItem -LiteralPath $wfOutputDir -File -Filter "*.html" -ErrorAction SilentlyContinue).Count -gt 0)
        if ($installedHtmlReport -and $hasHtmlOutput -and -not $usesHtmlReport) {
            Add-Failure "[Tools] Approved HTML Report tool ($installedHtmlReport) is installed locally, but $relPath generates HTML output without using it (use HTMLReport in Custom HTML Template mode)"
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

    # Every workflow (both <Suite> Demo Overview.yxmd and each use-case .yxmd) must have a single-page A4 PDF One Pager
    $onePagerPath = Join-Path $wfDir ($wf.BaseName + " - One Pager.pdf")
    if (-not (Test-Path -LiteralPath $onePagerPath)) {
        Add-Failure "[Output] Missing A4 PDF one-pager: $($wf.BaseName) - One Pager.pdf"
    }
    else {
        $pdfBytes = [System.IO.File]::ReadAllBytes($onePagerPath)
        $pdfText = [System.Text.Encoding]::GetEncoding("ISO-8859-1").GetString($pdfBytes)
        $pageCount = [regex]::Matches($pdfText, '/Type\s*/Page(?![sA-Za-z])').Count
        if ($pageCount -ne 1) {
            Add-Failure "[Output] Expected single-page PDF (pages=1) for $($wf.BaseName) - One Pager.pdf, found $pageCount"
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

# 4. HTML Audits (overview.html, summary.html, and generated HTML5 reports)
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

    # Generated output HTML5 reports must have zero {{...}} placeholders and zero external CDN links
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
