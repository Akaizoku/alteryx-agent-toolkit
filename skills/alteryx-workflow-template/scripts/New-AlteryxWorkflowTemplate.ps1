<#
.SYNOPSIS
    Generates an Alteryx Designer Desktop workflow template (.yxtd) compliant with Alteryx Brand Guidelines.

.DESCRIPTION
    Renders a 1920x96 PNG header banner (BG_Image) and a 160x82 PNG gallery thumbnail (TemplateImage)
    following Alteryx Brand Guidelines (Snow, Dove, Slate neutral canvas; Ocean, Orchid, Sunflower,
    Mint accents; 45-degree Sunrise gradient; monochrome alteryx wordmark with >= 1x 'x'-height clear space;
    Inter / Arial typography; 8px modular grid and 12-column 1200px layout), and writes a complete .yxtd
    XML file for Alteryx Designer Desktop.

.PARAMETER Name
    Category or banner title displayed in the right-hand block of the header banner and thumbnail.

.PARAMETER OutputPath
    Destination file path for the generated .yxtd file. Defaults to "./<Name>.yxtd".

.PARAMETER Layout
    Template layout structure: "standard" (Banner + Title + Description + Stage ToolContainers) or
    "banner-only" (Header Banner TextBox only, matching Live Demo.yxtd). Defaults to "standard".

.PARAMETER Theme
    Banner neutral theme: "dark" (Slate #1E1E1E background with Snow #FFFFFF wordmark) or
    "light" (Dove #F0F0F0 background with Slate #1E1E1E wordmark). Defaults to "dark".

.PARAMETER Accent
    Accent color for the banner category block: "ocean" (#006FE5, default), "sunrise" (45-deg #FFC500 -> #F569FF),
    "orchid" (#F569FF), "sunflower" (#FFC500), or "mint" (#00F2A2).

.PARAMETER Font
    Typeface for .yxtd XML nodes and banner text: "Inter" (primary brand font, default) or
    "Arial" (sanctioned Latin fallback).

.PARAMETER Title
    Default text inside the workflow Title TextBox (Node 2). Defaults to "Title".

.PARAMETER Description
    Default text inside the workflow Description TextBox (Node 3). Defaults to "Description".

.PARAMETER TemplateDescription
    Template gallery description under <Properties><Template><Description>.
    Defaults to "<Name> workflow template with banner".

.PARAMETER Owner
    Template owner metadata under <Properties><Template><Owner>. Defaults to the current OS username (fallback: "Alteryx").

.PARAMETER Company
    Company metadata under <MetaInfo><Company>. Defaults to "Alteryx".

.PARAMETER Copyright
    Copyright metadata under <MetaInfo><Copyright>. Defaults to "2026".

.PARAMETER Tagline
    Optional tagline rendered in a brand text lockup (separated by a pipe '|') to the right of the wordmark.

.PARAMETER ClientLogoPath
    Optional path to a transparent PNG (or raster image) customer logo/emblem rendered to the right of the '|'
    divider in the 1920x96 banner (paired with -Tagline to produce the 'alteryx | [Logo] Client Name' lockup).

.PARAMETER TintClientLogo
    When specified alongside -ClientLogoPath, tints non-transparent pixels of the customer logo to match the
    banner's monochrome wordmark color (Snow #FFFFFF on dark theme, Slate #1E1E1E on light theme).

.PARAMETER Stages
    Array or comma-separated list of stage ToolContainer captions for the "standard" layout.
    Defaults to @("Data input", "Data preparation", "Data transformation", "Data formatting", "Data output").

.PARAMETER ContainerBorder
    Border and caption color for ToolContainers on Dove (#F0F0F0) fill: "slate" (#1E1E1E, default) or "ocean" (#006FE5).

.PARAMETER YxmdVer
    Alteryx document version attribute on <AlteryxDocument>. Defaults to "2024.1".
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateNotNullOrEmpty()]
    [string]$Name,

    [Parameter(Position = 1)]
    [string]$OutputPath = "",

    [ValidateSet("standard", "banner-only")]
    [string]$Layout = "standard",

    [ValidateSet("dark", "light")]
    [string]$Theme = "dark",

    [ValidateSet("ocean", "sunrise", "orchid", "sunflower", "mint")]
    [string]$Accent = "ocean",

    [ValidateSet("Inter", "Arial")]
    [string]$Font = "Inter",

    [string]$Title = "Title",

    [string]$Description = "Description",

    [string]$TemplateDescription = "",

    [string]$Owner = "",

    [string]$Company = "Alteryx",

    [string]$Copyright = "2026",

    [string]$Tagline = "",

    [string]$ClientLogoPath = "",

    [switch]$TintClientLogo,

    [string[]]$Stages = @("Data input", "Data preparation", "Data transformation", "Data formatting", "Data output"),

    [ValidateSet("slate", "ocean")]
    [string]$ContainerBorder = "slate",

    [string]$YxmdVer = "2024.1"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Drawing

if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $OutputPath = Join-Path (Get-Location).Path "$Name.yxtd"
} elseif (Test-Path $OutputPath -PathType Container) {
    $OutputPath = Join-Path $OutputPath "$Name.yxtd"
}

if ([string]::IsNullOrWhiteSpace($TemplateDescription)) {
    $TemplateDescription = "$Name workflow template with banner"
}

if ([string]::IsNullOrWhiteSpace($Owner)) {
    $Owner = if (-not [string]::IsNullOrWhiteSpace($env:USERNAME)) {
        $env:USERNAME
    } elseif (-not [string]::IsNullOrWhiteSpace($env:USER)) {
        $env:USER
    } else {
        "Alteryx"
    }
}

# Normalize comma-separated stages if passed as a single string
if ($Stages.Count -eq 1 -and $Stages[0] -match ',') {
    $Stages = $Stages[0].Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" }
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$LogoAssetPath = Join-Path (Split-Path -Parent $ScriptDir) "assets\alteryx-wordmark.png"
if (-not (Test-Path $LogoAssetPath)) {
    throw "Required brand wordmark asset not found at: $LogoAssetPath"
}

function New-ColorFromHex([string]$hex, [int]$alpha = 255) {
    $h = $hex.TrimStart('#')
    return [System.Drawing.Color]::FromArgb(
        $alpha,
        [Convert]::ToInt32($h.Substring(0, 2), 16),
        [Convert]::ToInt32($h.Substring(2, 2), 16),
        [Convert]::ToInt32($h.Substring(4, 2), 16)
    )
}

function Get-TintedLogo([string]$path, [System.Drawing.Color]$tint) {
    $raw = [System.Drawing.Bitmap]::new($path)
    $tinted = [System.Drawing.Bitmap]::new($raw.Width, $raw.Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    for ($y = 0; $y -lt $raw.Height; $y++) {
        for ($x = 0; $x -lt $raw.Width; $x++) {
            $a = $raw.GetPixel($x, $y).A
            if ($a -gt 0) {
                $tinted.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($a, $tint.R, $tint.G, $tint.B))
            }
        }
    }
    $raw.Dispose()
    return $tinted
}

function Resolve-RenderFontName([string]$preferred) {
    $installed = [System.Drawing.Text.InstalledFontCollection]::new().Families | Select-Object -ExpandProperty Name
    if ($installed -contains $preferred) {
        return $preferred
    }
    return "Arial"
}

function Convert-BitmapToBase64([System.Drawing.Bitmap]$bitmap) {
    $ms = [System.IO.MemoryStream]::new()
    $bitmap.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    $bytes = $ms.ToArray()
    $ms.Dispose()
    return [Convert]::ToBase64String($bytes)
}

function Escape-XmlText([string]$text) {
    if ($null -eq $text) { return "" }
    return [System.Security.SecurityElement]::Escape($text)
}

# --- Official Alteryx Brand Guidelines Core Palette ---
$cSnow      = New-ColorFromHex "#FFFFFF"
$cDove      = New-ColorFromHex "#F0F0F0"
$cSlate     = New-ColorFromHex "#1E1E1E"
$cOcean     = New-ColorFromHex "#006FE5"
$cOrchid    = New-ColorFromHex "#F569FF"
$cSunflower = New-ColorFromHex "#FFC500"
$cMint      = New-ColorFromHex "#00F2A2"

$isDark        = ($Theme -eq "dark")
$bgColor       = if ($isDark) { $cSlate } else { $cDove }
$logoColor     = if ($isDark) { $cSnow } else { $cSlate }
$shapeFill1    = if ($isDark) { New-ColorFromHex "#2A2A2A" } else { New-ColorFromHex "#E2E2E2" }
$shapeFill2    = if ($isDark) { New-ColorFromHex "#333333" } else { New-ColorFromHex "#D6D6D6" }
$gridDotColor  = if ($isDark) { New-ColorFromHex "#FFFFFF" 95 } else { New-ColorFromHex "#1E1E1E" 80 }
$lineColor     = if ($isDark) { New-ColorFromHex "#F0F0F0" 150 } else { New-ColorFromHex "#1E1E1E" 130 }

switch ($Accent.ToLower()) {
    "ocean"     { $blockColor = $cOcean;     $blockTextColor = $cSnow }
    "orchid"    { $blockColor = $cOrchid;    $blockTextColor = $cSlate }
    "sunflower" { $blockColor = $cSunflower; $blockTextColor = $cSlate }
    "mint"      { $blockColor = $cMint;      $blockTextColor = $cSlate }
    "sunrise"   { $blockColor = $cOcean;     $blockTextColor = $cSlate }
}

$renderFont = Resolve-RenderFontName $Font

# --- 1. Render 1920x96 Header Banner (BG_Image) ---
$bannerBmp = [System.Drawing.Bitmap]::new(1920, 96, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bannerBmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.Clear($bgColor)

# Monochrome alteryx wordmark (Snow on Slate, Slate on Dove)
# Height = 40px (5 * 8px), y = 28px -> 28px top/bottom clear space (> 22.5px height of 'x')
$logoBmp = Get-TintedLogo -path $LogoAssetPath -tint $logoColor
$logoH = 40.0
$logoW = [float]($logoBmp.Width * ($logoH / $logoBmp.Height))
$logoX = 40.0
$logoY = 28.0
$g.DrawImage($logoBmp, [System.Drawing.RectangleF]::new($logoX, $logoY, $logoW, $logoH))
$logoBmp.Dispose()

# Optional Co-Branded / Text Lockup (pipe '|' spaced 1x width of 'x' = 24px)
$hasClientLogo = -not [string]::IsNullOrWhiteSpace($ClientLogoPath)
$hasTagline    = -not [string]::IsNullOrWhiteSpace($Tagline)

if ($hasClientLogo -or $hasTagline) {
    $xWidth = 24.0
    $pipeX = $logoX + $logoW + $xWidth
    $pipePen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(140, $logoColor.R, $logoColor.G, $logoColor.B), 1.5)
    $g.DrawLine($pipePen, $pipeX, $logoY, $pipeX, $logoY + $logoH)
    $pipePen.Dispose()

    $cursorX = $pipeX + $xWidth

    if ($hasClientLogo) {
        if (-not (Test-Path -LiteralPath $ClientLogoPath)) {
            throw "Client logo asset not found at: $ClientLogoPath"
        }
        if ([System.IO.Path]::GetExtension($ClientLogoPath).ToLowerInvariant() -eq ".svg") {
            throw "ClientLogoPath must be a raster image (transparent PNG recommended), not SVG: $ClientLogoPath"
        }

        $clientBmp = if ($TintClientLogo) {
            Get-TintedLogo -path $ClientLogoPath -tint $logoColor
        } else {
            [System.Drawing.Bitmap]::new($ClientLogoPath)
        }

        $maxClientH = 40.0
        $maxClientW = 200.0
        $scale = [Math]::Min($maxClientH / $clientBmp.Height, $maxClientW / $clientBmp.Width)
        $clientW = [float]($clientBmp.Width * $scale)
        $clientH = [float]($clientBmp.Height * $scale)
        $clientY = [float]((96.0 - $clientH) / 2.0)

        $g.DrawImage($clientBmp, [System.Drawing.RectangleF]::new($cursorX, $clientY, $clientW, $clientH))
        $clientBmp.Dispose()

        $cursorX += $clientW + 16.0
    }

    if ($hasTagline) {
        $tagFontSize  = if ($hasClientLogo) { 22.0 } else { 18.0 }
        $tagFontStyle = if ($hasClientLogo) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
        $tagFont  = [System.Drawing.Font]::new($renderFont, $tagFontSize, $tagFontStyle, [System.Drawing.GraphicsUnit]::Pixel)
        $tagBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(235, $logoColor.R, $logoColor.G, $logoColor.B))
        $tagSf    = [System.Drawing.StringFormat]::new()
        $tagSf.LineAlignment = [System.Drawing.StringAlignment]::Center
        $availW   = [float][Math]::Max(120.0, 824.0 - $cursorX)
        $g.DrawString($Tagline, $tagFont, $tagBrush, [System.Drawing.RectangleF]::new($cursorX, 0, $availW, 96), $tagSf)
        $tagFont.Dispose()
        $tagBrush.Dispose()
        $tagSf.Dispose()
    }
}

# Foundational geometric shapes & uniform 8px data grid (Brand Illustration Library)
$brush1 = [System.Drawing.SolidBrush]::new($shapeFill1)
$brush2 = [System.Drawing.SolidBrush]::new($shapeFill2)
$g.FillPie($brush1, 960, -32, 160, 160, -90, 180)

$chev1 = [System.Drawing.PointF[]]@(
    [System.Drawing.PointF]::new(1120, 8),
    [System.Drawing.PointF]::new(1192, 48),
    [System.Drawing.PointF]::new(1120, 88)
)
$chev2 = [System.Drawing.PointF[]]@(
    [System.Drawing.PointF]::new(1176, 8),
    [System.Drawing.PointF]::new(1248, 48),
    [System.Drawing.PointF]::new(1176, 88)
)
$g.FillPolygon($brush1, $chev1)
$g.FillPolygon($brush2, $chev2)
$brush1.Dispose()
$brush2.Dispose()

$dotBrush = [System.Drawing.SolidBrush]::new($gridDotColor)
for ($gx = 848; $gx -le 944; $gx += 8) {
    for ($gy = 16; $gy -le 80; $gy += 8) {
        $g.FillEllipse($dotBrush, $gx - 1.5, $gy - 1.5, 3.0, 3.0)
    }
}
for ($gx = 1248; $gx -le 1304; $gx += 8) {
    for ($gy = 16; $gy -le 64; $gy += 8) {
        $g.FillEllipse($dotBrush, $gx - 1.5, $gy - 1.5, 3.0, 3.0)
    }
}
$dotBrush.Dispose()

# Forward horizontal arrow (1.5pt+ min stroke, never downward-facing)
$linePen = [System.Drawing.Pen]::new($lineColor, 2.0)
$g.DrawLine($linePen, 920, 48, 992, 48)
$g.DrawLine($linePen, 982, 38, 992, 48)
$g.DrawLine($linePen, 982, 58, 992, 48)
$linePen.Dispose()

# Category / Template Block (x=1312, y=16, w=608, h=64 -> 8px modular grid)
$blockRect = [System.Drawing.RectangleF]::new(1312, 16, 608, 64)
if ($Accent.ToLower() -eq "sunrise") {
    $blockBrush = [System.Drawing.Drawing2D.LinearGradientBrush]::new($blockRect, $cSunflower, $cOrchid, 45.0)
} else {
    $blockBrush = [System.Drawing.SolidBrush]::new($blockColor)
}
$g.FillRectangle($blockBrush, $blockRect)
$blockBrush.Dispose()

# Signature 45-degree Sunrise Gradient Accent Bar (x=1264, y=72, w=96, h=12)
$accentRect = [System.Drawing.RectangleF]::new(1264, 72, 96, 12)
if ($Accent.ToLower() -eq "sunrise") {
    $accentBrush = [System.Drawing.SolidBrush]::new($cOcean)
} else {
    $accentBrush = [System.Drawing.Drawing2D.LinearGradientBrush]::new($accentRect, $cSunflower, $cOrchid, 45.0)
}
$g.FillRectangle($accentBrush, $accentRect)
$accentBrush.Dispose()

# Category Title Text
$fontSize = 34.0
if ($Name.Length -gt 22) { $fontSize = 27.0 }
elseif ($Name.Length -gt 18) { $fontSize = 30.0 }
elseif ($Name.Length -gt 15) { $fontSize = 32.0 }

$titleFont = [System.Drawing.Font]::new($renderFont, $fontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$titleBrush = [System.Drawing.SolidBrush]::new($blockTextColor)
$sf = [System.Drawing.StringFormat]::new()
$sf.Alignment = [System.Drawing.StringAlignment]::Center
$sf.LineAlignment = [System.Drawing.StringAlignment]::Center
$g.DrawString($Name, $titleFont, $titleBrush, [System.Drawing.RectangleF]::new(1320, 16, 592, 64), $sf)
$titleFont.Dispose()
$titleBrush.Dispose()
$sf.Dispose()

$bgImageBase64 = Convert-BitmapToBase64 $bannerBmp
$g.Dispose()
$bannerBmp.Dispose()

# --- 2. Render 160x82 Gallery Thumbnail (TemplateImage) ---
$thumbBmp = [System.Drawing.Bitmap]::new(160, 82, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$gt = [System.Drawing.Graphics]::FromImage($thumbBmp)
$gt.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$gt.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$gt.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$gt.Clear($bgColor)

$tDotBrush = [System.Drawing.SolidBrush]::new($gridDotColor)
for ($gx = 4; $gx -le 140; $gx += 6) {
    for ($gy = 24; $gy -le 60; $gy += 6) {
        $gt.FillEllipse($tDotBrush, $gx - 0.8, $gy - 0.8, 1.6, 1.6)
    }
}
$tDotBrush.Dispose()

$tBlockRect = [System.Drawing.RectangleF]::new(10, 30, 150, 24)
if ($Accent.ToLower() -eq "sunrise") {
    $tBlockBrush = [System.Drawing.Drawing2D.LinearGradientBrush]::new($tBlockRect, $cSunflower, $cOrchid, 45.0)
} else {
    $tBlockBrush = [System.Drawing.SolidBrush]::new($blockColor)
}
$gt.FillRectangle($tBlockBrush, $tBlockRect)
$tBlockBrush.Dispose()

$tAccentRect = [System.Drawing.RectangleF]::new(0, 50, 22, 5)
if ($Accent.ToLower() -eq "sunrise") {
    $tAccentBrush = [System.Drawing.SolidBrush]::new($cOcean)
} else {
    $tAccentBrush = [System.Drawing.Drawing2D.LinearGradientBrush]::new($tAccentRect, $cSunflower, $cOrchid, 45.0)
}
$gt.FillRectangle($tAccentBrush, $tAccentRect)
$tAccentBrush.Dispose()

$tFontSize = 11.5
if ($Name.Length -gt 22) { $tFontSize = 8.5 }
elseif ($Name.Length -gt 18) { $tFontSize = 9.5 }
elseif ($Name.Length -gt 15) { $tFontSize = 10.5 }

$tFont = [System.Drawing.Font]::new($renderFont, $tFontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$tBrush = [System.Drawing.SolidBrush]::new($blockTextColor)
$tsf = [System.Drawing.StringFormat]::new()
$tsf.Alignment = [System.Drawing.StringAlignment]::Center
$tsf.LineAlignment = [System.Drawing.StringAlignment]::Center
$gt.DrawString($Name, $tFont, $tBrush, [System.Drawing.RectangleF]::new(12, 30, 146, 24), $tsf)
$tFont.Dispose()
$tBrush.Dispose()
$tsf.Dispose()

$templateImageBase64 = Convert-BitmapToBase64 $thumbBmp
$gt.Dispose()
$thumbBmp.Dispose()

# --- 3. Assemble .yxtd XML ---
$bannerFillR = $bgColor.R
$bannerFillG = $bgColor.G
$bannerFillB = $bgColor.B
$bannerTextColorXml = if ($isDark) { '<TextColor name="White" />' } else { '<TextColor r="30" g="30" b="30" />' }

$containerStrokeHex = if ($ContainerBorder -eq "ocean") { "#006FE5" } else { "#1E1E1E" }
$containerFillHex   = "#F0F0F0" # Dove neutral canvas

$nodesXml = [System.Text.StringBuilder]::new()

# Node 1: Header Banner TextBox (8px modular grid: x=56, y=56, width=1200, height=60 [20:1 ratio for 1920x96])
[void]$nodesXml.AppendLine(@"
    <Node ToolID="1">
      <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
        <Position x="56" y="56" width="1200" height="60" />
      </GuiSettings>
      <Properties>
        <Configuration>
          <Text />
          <Font name="$Font" size="20.25" style="1" />
          $bannerTextColorXml
          <FillColor r="$bannerFillR" g="$bannerFillG" b="$bannerFillB" />
          <Shape shape="0" />
          <Justification Justification="4" />
          <BG_Image>$bgImageBase64</BG_Image>
        </Configuration>
        <Annotation DisplayMode="0">
          <Name />
          <DefaultAnnotationText />
          <Left value="False" />
        </Annotation>
      </Properties>
    </Node>
"@)

if ($Layout -eq "standard") {
    $escapedTitle = Escape-XmlText $Title
    $escapedDesc  = Escape-XmlText $Description

    # Node 2: Workflow Title (Header 1 - Bold 24pt, Slate #1E1E1E text on Snow #FFFFFF)
    # Node 3: Workflow Description (Body - Regular 9.75pt, Slate #1E1E1E text on Snow #FFFFFF)
    [void]$nodesXml.AppendLine(@"
    <Node ToolID="2">
      <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
        <Position x="56" y="128" width="1200" height="40" />
      </GuiSettings>
      <Properties>
        <Configuration>
          <Text>$escapedTitle</Text>
          <Font name="$Font" size="24" style="1" />
          <TextColor r="30" g="30" b="30" />
          <FillColor name="White" />
          <Shape shape="3" />
          <Justification Justification="3" />
        </Configuration>
        <Annotation DisplayMode="0">
          <Name />
          <DefaultAnnotationText />
          <Left value="False" />
        </Annotation>
      </Properties>
    </Node>
    <Node ToolID="3">
      <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
        <Position x="56" y="176" width="1200" height="24" />
      </GuiSettings>
      <Properties>
        <Configuration>
          <Text>$escapedDesc</Text>
          <Font name="$Font" size="9.75" style="0" />
          <TextColor r="30" g="30" b="30" />
          <FillColor name="White" />
          <Shape shape="3" />
          <Justification Justification="3" />
        </Configuration>
        <Annotation DisplayMode="0">
          <Name />
          <DefaultAnnotationText />
          <Left value="False" />
        </Annotation>
      </Properties>
    </Node>
"@)

    # Calculate 8px-aligned stage containers across 1200px total width with 24px (3*8px) gutters
    $stageSpecs = @()
    if ($Stages.Count -eq 5 -and
        $Stages[0] -eq "Data input" -and
        $Stages[1] -eq "Data preparation" -and
        $Stages[2] -eq "Data transformation" -and
        $Stages[3] -eq "Data formatting" -and
        $Stages[4] -eq "Data output") {
        # Canonical 5-stage Alteryx workflow layout snapped to 8px modular grid:
        # 168 + 24 + 288 + 24 + 272 + 24 + 208 + 24 + 168 = 1200px
        $stageSpecs = @(
            @{ ToolID = 4;  Child1 = 5;  Child2 = 6;  Caption = "Data input";          Annotation = "Data ingestion";      X = 56;   Y = 216; W = 168; H = 376 },
            @{ ToolID = 9;  Child1 = 7;  Child2 = 8;  Caption = "Data preparation";    Annotation = "Data preparation";    X = 248;  Y = 216; W = 288; H = 376 },
            @{ ToolID = 12; Child1 = 10; Child2 = 11; Caption = "Data formatting";     Annotation = "Data formatting";     X = 856;  Y = 216; W = 208; H = 376 },
            @{ ToolID = 15; Child1 = 13; Child2 = 14; Caption = "Data transformation"; Annotation = "Data transformation"; X = 560;  Y = 216; W = 272; H = 376 },
            @{ ToolID = 18; Child1 = 16; Child2 = 17; Caption = "Data output";         Annotation = "Data output";         X = 1088; Y = 216; W = 168; H = 376 }
        )
    } else {
        $n = $Stages.Count
        $gutter = 24
        $totalGutter = $gutter * ($n - 1)
        $availW = 1200 - $totalGutter
        $baseW = [int]([Math]::Floor(($availW / $n) / 8.0) * 8)
        $remW = $availW - ($baseW * $n)
        $curX = 56
        $nextToolId = 4
        for ($i = 0; $i -lt $n; $i++) {
            $extra = if ($remW -ge 8) { 8 } else { 0 }
            if ($remW -ge 8) { $remW -= 8 }
            $w = $baseW + $extra
            $c1 = $nextToolId + 1
            $c2 = $nextToolId + 2
            $tid = $nextToolId
            $nextToolId += 3
            $stageSpecs += @{
                ToolID     = $tid
                Child1     = $c1
                Child2     = $c2
                Caption    = $Stages[$i]
                Annotation = $Stages[$i]
                X          = $curX
                Y          = 216
                W          = $w
                H          = 376
            }
            $curX += $w + $gutter
        }
    }

    foreach ($st in $stageSpecs) {
        $capXml = Escape-XmlText $st.Caption
        $annXml = Escape-XmlText $st.Annotation
        # Child spacer TextBoxes positioned at Margin=24 inside the container
        $c1X = $st.X + 24
        $c1Y = $st.Y + 48
        $c2X = $st.X + $st.W - 36
        $c2Y = $st.Y + $st.H - 36

        [void]$nodesXml.AppendLine(@"
    <Node ToolID="$($st.ToolID)">
      <GuiSettings Plugin="AlteryxGuiToolkit.ToolContainer.ToolContainer">
        <Position x="$($st.X)" y="$($st.Y)" width="$($st.W)" height="$($st.H)" />
      </GuiSettings>
      <Properties>
        <Configuration>
          <Caption>$capXml</Caption>
          <Style TextColor="$containerStrokeHex" FillColor="$containerFillHex" BorderColor="$containerStrokeHex" Transparency="25" Margin="24" />
          <Disabled value="False" />
          <Folded value="False" />
        </Configuration>
        <Annotation DisplayMode="0">
          <Name />
          <AnnotationText>$annXml</AnnotationText>
          <DefaultAnnotationText />
          <Left value="False" />
        </Annotation>
      </Properties>
      <ChildNodes>
        <Node ToolID="$($st.Child1)">
          <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
            <Position x="$c1X" y="$c1Y" width="12" height="12" />
          </GuiSettings>
          <Properties>
            <Configuration>
              <Text><![CDATA[ ]]></Text>
              <Font name="$Font" size="8.25" style="0" />
              <TextColor r="30" g="30" b="30" />
              <FillColor name="White" />
              <Shape shape="3" />
              <Justification Justification="4" />
            </Configuration>
            <Annotation DisplayMode="0">
              <Name />
              <DefaultAnnotationText />
              <Left value="False" />
            </Annotation>
          </Properties>
        </Node>
        <Node ToolID="$($st.Child2)">
          <GuiSettings Plugin="AlteryxGuiToolkit.TextBox.TextBox">
            <Position x="$c2X" y="$c2Y" width="12" height="12" />
          </GuiSettings>
          <Properties>
            <Configuration>
              <Text><![CDATA[ ]]></Text>
              <Font name="$Font" size="8.25" style="0" />
              <TextColor r="30" g="30" b="30" />
              <FillColor name="White" />
              <Shape shape="3" />
              <Justification Justification="4" />
            </Configuration>
            <Annotation DisplayMode="0">
              <Name />
              <DefaultAnnotationText />
              <Left value="False" />
            </Annotation>
          </Properties>
        </Node>
      </ChildNodes>
    </Node>
"@)
    }
}

$workflowId = [Guid]::NewGuid().ToString()
$originId   = [Guid]::NewGuid().ToString()
$fileName   = Split-Path -Leaf $OutputPath
$escapedFileName = Escape-XmlText $fileName
$escapedOwner    = Escape-XmlText $Owner
$escapedCompany  = Escape-XmlText $Company
$escapedCopy     = Escape-XmlText $Copyright
$escapedTmplDesc = Escape-XmlText $TemplateDescription
$escapedMetaName = Escape-XmlText $Name

$yxtdXml = @"
<?xml version="1.0" encoding="UTF-8"?>
<AlteryxDocument yxmdVer="$YxmdVer" RunE2="T">
  <Nodes>
$($nodesXml.ToString().TrimEnd())
  </Nodes>
  <Connections />
  <Properties>
    <Memory default="True" />
    <GlobalRecordLimit value="0" />
    <TempFiles default="True" />
    <Annotation on="True" includeToolName="False" />
    <ConvErrorLimit value="10" />
    <ConvErrorLimit_Stop value="False" />
    <CancelOnError value="False" />
    <DisableBrowse value="False" />
    <EnablePerformanceProfiling value="False" />
    <RunWithE2 value="True" />
    <PredictiveToolsCodePage value="1252" />
    <DisableAllOutput value="False" />
    <ShowAllMacroMessages value="False" />
    <ShowConnectionStatusIsOn value="True" />
    <ShowConnectionStatusOnlyWhenRunning value="True" />
    <ZoomLevel value="0" />
    <LayoutType>Horizontal</LayoutType>
    <IsTemplate value="True" />
    <MetaInfo>
      <NameIsFileName value="True" />
      <Name>$escapedMetaName</Name>
      <Description />
      <RootToolName />
      <ToolVersion />
      <ToolInDb value="False" />
      <CategoryName />
      <SearchTags />
      <Author />
      <Company>$escapedCompany</Company>
      <Copyright>$escapedCopy</Copyright>
      <DescriptionLink actual="" displayed="" />
      <Example>
        <Description />
        <File />
      </Example>
      <WorkflowId value="$workflowId" />
      <Telemetry>
        <PreviousWorkflowId value="$originId" />
        <OriginWorkflowId value="$originId" />
      </Telemetry>
      <PlatformWorkflowId value="" />
    </MetaInfo>
    <Template>
      <Owner>$escapedOwner</Owner>
      <FileName>$escapedFileName</FileName>
      <TemplateImage>$templateImageBase64</TemplateImage>
      <Description>$escapedTmplDesc</Description>
    </Template>
    <Events>
      <Enabled value="True" />
    </Events>
  </Properties>
</AlteryxDocument>
"@

$outParent = Split-Path -Parent $OutputPath
if (-not [string]::IsNullOrWhiteSpace($outParent) -and -not (Test-Path $outParent)) {
    New-Item -ItemType Directory -Force -Path $outParent | Out-Null
}

$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllText($OutputPath, $yxtdXml, $utf8NoBom)
Write-Output "Generated Alteryx workflow template: $OutputPath (Layout=$Layout, Theme=$Theme, Accent=$Accent, Font=$Font)"
