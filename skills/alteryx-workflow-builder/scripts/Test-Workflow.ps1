<#
.SYNOPSIS
    Automated XML, layout, brand, and portability audit for standalone Alteryx workflows (.yxmd).
.DESCRIPTION
    Verifies Alteryx Brand Guidelines compliance (zero legacy colors), AMP/E2 engine settings,
    complete <MetaInfo>, 1200x60 header banner, <Shape shape="3" /> on all TextBox comments,
    uniform top/bottom stage ToolContainer alignment (12x12 whitespace spacers), minimum
    1-grid-space (12px) container gaps, GDI+ comment text non-truncation, minimum 5-grid-space
    (60px / 120px pitch) standard tool spacing and 9-grid-space (108px / 168px pitch) Interface
    tool spacing, zero backward visible wires, named multi-input connections, and relative path
    portability.
.PARAMETER Path
    Path to a single .yxmd workflow file or a directory to scan recursively for *.yxmd files.
.PARAMETER SkipBannerCheck
    Skip the 1200x60 banner warning check (useful for non-standard wrapper workflows such as
    an Explorer Box overview menu).
.PARAMETER PassThru
    Return a structured result object (Failures, Warnings, WorkflowCount, Passed) instead of
    printing a summary and exiting. Used by downstream auditors such as Test-DemoSuite.ps1.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Path,

    [switch]$SkipBannerCheck,

    [switch]$PassThru
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$resolvedTarget = (Resolve-Path -LiteralPath $Path).Path
$failures = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]

function Add-Failure([string]$Message) { $failures.Add($Message) }
function Add-Warning([string]$Message) { $warnings.Add($Message) }

if (Test-Path -LiteralPath $resolvedTarget -PathType Leaf) {
    $workflows = @(Get-Item -LiteralPath $resolvedTarget)
    $baseRoot  = Split-Path -Parent $resolvedTarget
}
else {
    $workflows = @(Get-ChildItem -LiteralPath $resolvedTarget -Recurse -File -Filter "*.yxmd")
    $baseRoot  = $resolvedTarget
}

if (-not $PassThru) {
    Write-Host "Auditing Alteryx workflow(s) at: $resolvedTarget" -ForegroundColor Cyan
}

if ($workflows.Count -eq 0) {
    Add-Failure "[Structure] No .yxmd workflows found at $resolvedTarget"
}

$legacyColors = @("#00263E", "#AA9767", "#314C4A", "#ECF2F2")
$layoutPlugins = @(
    "AlteryxGuiToolkit.TextBox.TextBox",
    "AlteryxGuiToolkit.HtmlBox.HtmlBox",
    "AlteryxGuiToolkit.ToolContainer.ToolContainer",
    "AlteryxGuiToolkit.ControlContainer.ControlContainer"
)

foreach ($wf in $workflows) {
    $relPath = if ($wf.FullName.StartsWith($baseRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        $wf.FullName.Substring($baseRoot.Length).TrimStart('\')
    } else {
        $wf.Name
    }
    $wfDir  = Split-Path -Parent $wf.FullName
    $rawXml = Get-Content -LiteralPath $wf.FullName -Raw -ErrorAction SilentlyContinue

    if ([string]::IsNullOrWhiteSpace($rawXml)) {
        Add-Failure "[XML] Empty workflow file: $relPath"
        continue
    }

    # 1. Legacy Brand Color & Hardcoded Path Audit
    foreach ($hex in $legacyColors) {
        if ($rawXml -match [regex]::Escape($hex)) {
            Add-Failure "[Brand] Legacy color $hex found in $relPath"
        }
    }

    $absMatches = [regex]::Matches($rawXml, '(?i)[A-Z]:\\(?:Users|Projects|Work|Repos|Documents|Temp|ProgramData)\\[^\s"''<>]+')
    foreach ($m in $absMatches) {
        Add-Failure "[Portability] Hardcoded absolute path '$($m.Value)' found in $relPath"
    }

    # 2. Parse XML
    try {
        [xml]$xml = $rawXml
    }
    catch {
        Add-Failure "[XML] Failed to parse $relPath : $_"
        continue
    }

    # 3. AMP/E2 Engine & Horizontal Layout Audit
    $docEl = $xml.AlteryxDocument
    if ($null -eq $docEl) {
        Add-Failure "[XML] Missing <AlteryxDocument> root element in $relPath"
        continue
    }
    if ($docEl.GetAttribute("RunE2") -ne "T") {
        Add-Warning "[Engine] Expected RunE2=`"T`" on <AlteryxDocument> in $relPath"
    }
    $runWithE2 = $docEl.Properties.RunWithE2
    if ($null -eq $runWithE2 -or $runWithE2.GetAttribute("value") -ne "True") {
        Add-Warning "[Engine] Expected <RunWithE2 value=`"True`" /> in $relPath"
    }
    $layoutType = [string]$docEl.Properties.LayoutType
    if ($layoutType -ne "Horizontal") {
        Add-Warning "[Canvas] Expected <LayoutType>Horizontal</LayoutType> in $relPath (found '$layoutType')"
    }

    # 4. Complete <MetaInfo> Audit
    $meta = $docEl.Properties.MetaInfo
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

    # 5. Relative <URL> Resolution Audit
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

    # 6. Banner Presence Check
    if (-not $SkipBannerCheck) {
        if ($rawXml -notmatch 'width="1200"\s+height="60"') {
            Add-Warning "[Canvas] Expected 1200x60 banner not matched in $relPath"
        }
    }

    # 7. Tool Spacing Audit (5-grid-space / 120px standard pitch; 9-grid-space / 168px Interface pitch)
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

    # 8. Enforce Shape = None (shape="3") on every TextBox comment
    foreach ($tb in $xml.SelectNodes("//Node[GuiSettings/@Plugin='AlteryxGuiToolkit.TextBox.TextBox']")) {
        $shapeNode = $tb.Properties.Configuration.Shape
        $shapeVal  = if ($shapeNode) { [string]$shapeNode.GetAttribute("shape") } else { "" }
        if ($shapeVal -ne "3") {
            Add-Failure "[Canvas] TextBox ToolID $($tb.GetAttribute('ToolID')) in $relPath must have <Shape shape=`"3`" /> (None), found '$shapeVal'"
        }
    }

    # 9. Audit Stage ToolContainers: comments, GDI+ truncation, clearance, alignment, and 12px gaps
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
                if (-not [object]::ReferenceEquals($ce.ParentNode, $ref.ParentNode)) { continue }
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

            # Enforce minimum 1-grid-space (12px) clear gap between sibling ToolContainers (both XML and child-derived bounds)
            for ($i = 0; $i -lt $containerExtents.Count; $i++) {
                for ($j = $i + 1; $j -lt $containerExtents.Count; $j++) {
                    $a = $containerExtents[$i]
                    $b = $containerExtents[$j]
                    if (-not [object]::ReferenceEquals($a.ParentNode, $b.ParentNode)) { continue }

                    $xmlHorizGap = [Math]::Max($b.XmlLeft - $a.XmlRight, $a.XmlLeft - $b.XmlRight)
                    $xmlVertGap  = [Math]::Max($b.CtrTop - $a.CtrBottom, $a.CtrTop - $b.CtrBottom)
                    $xmlSep      = [Math]::Max($xmlHorizGap, $xmlVertGap)
                    if ($xmlSep -lt 12) {
                        Add-Failure "[Canvas] Container spacing violation in $relPath : '$($a.Caption)' (ToolID $($a.ToolID)) and '$($b.Caption)' (ToolID $($b.ToolID)) have XML gap=${xmlSep}px (< 12px / 1 grid space required to prevent overlap)"
                    }

                    $effHorizGap = [Math]::Max($b.EffLeft - $a.EffRight, $a.EffLeft - $b.EffRight)
                    $effVertGap  = [Math]::Max($b.EffTop - $a.EffBottom, $a.EffTop - $b.EffBottom)
                    $effSep      = [Math]::Max($effHorizGap, $effVertGap)
                    if ($effSep -lt 12 -and $xmlSep -ge 12) {
                        Add-Failure "[Canvas] Container child-derived spacing violation in $relPath : '$($a.Caption)' (ToolID $($a.ToolID)) and '$($b.Caption)' (ToolID $($b.ToolID)) expand around children+Margin to gap=${effSep}px (< 12px / 1 grid space required to prevent overlap)"
                    }
                }
            }
        }
    }
    finally {
        $measureG.Dispose()
        $measureBmp.Dispose()
    }

    # 10. Enforce no backward visible connections & check multi-input connection names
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
        $connName = [string]$conn.GetAttribute("name")
        if ($connName -match '^#\d+$') {
            $destId = if ($conn.Destination) { $conn.Destination.GetAttribute("ToolID") } else { "?" }
            Add-Warning "[Canvas] Default multi-input connection name '$connName' on ToolID $destId in $relPath (rename to a clear business stream name)"
        }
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
}

if ($PassThru) {
    return [PSCustomObject]@{
        WorkflowCount = $workflows.Count
        Failures      = @($failures)
        Warnings      = @($warnings)
        Passed        = ($failures.Count -eq 0)
    }
}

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

Write-Host "ALL WORKFLOW AUDIT CHECKS PASSED ($($workflows.Count) workflow(s), 0 failures, $($warnings.Count) warnings)." -ForegroundColor Green
exit 0
