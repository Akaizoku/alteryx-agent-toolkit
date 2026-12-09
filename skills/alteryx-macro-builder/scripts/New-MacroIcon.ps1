<#
.SYNOPSIS
    Generates or resizes an Alteryx macro icon (1024x1024 RGBA PNG) and optionally
    embeds 171x171 (<MacroImage>) and 256x256 (canvas <BG_Image>) base64 PNGs into a .yxmc file.

.DESCRIPTION
    Follows the alteryx-macro-builder visual language:
      - 1024x1024 32-bit RGBA PNG (100% transparent outside the circle)
      - Solid yellow #ffcd50 circle with 4px margin
      - Centered white (#FFFFFF) geometric line-art glyph (~42px stroke)
      - HighQualityBicubic downscaling to 171x171 (<MacroImage>) and 256x256 (canvas BG_Image)
      - Removes <MacroImageStd ... /> when embedding into a .yxmc

.PARAMETER SourcePng
    Optional path to an existing PNG icon. When omitted, a new 1024x1024 icon is generated
    using -Glyph and saved to -OutputPng.

.PARAMETER OutputPng
    Path where the generated 1024x1024 PNG should be written (default: .\Resources\icon.png).
    Ignored if -SourcePng is supplied.

.PARAMETER Glyph
    Built-in geometric white line-art glyph to render when generating a new icon:
    clock, filter, bolt, check, shield, or none (default: check).

.PARAMETER MacroPath
    Optional path to a .yxmc file. When supplied, embeds the 171x171 icon into
    <Properties><RuntimeProperties><MacroImage>, removes <MacroImageStd />, and
    optionally embeds the 256x256 icon into the canvas TextBox node specified by -CanvasIconNodeId.

.PARAMETER CanvasIconNodeId
    Optional ToolID of the canvas icon TextBox node (72x72 at x="56" y="126") whose
    <BG_Image> element will be updated with the 256x256 RGBA PNG base64 string.
#>
[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$SourcePng,

    [Parameter(Mandatory = $false)]
    [string]$OutputPng = ".\Resources\icon.png",

    [Parameter(Mandatory = $false)]
    [ValidateSet("clock", "filter", "bolt", "check", "shield", "none")]
    [string]$Glyph = "check",

    [Parameter(Mandatory = $false)]
    [string]$MacroPath,

    [Parameter(Mandatory = $false)]
    [int]$CanvasIconNodeId = 0
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Drawing

function New-ResizedBase64Png {
    param (
        [System.Drawing.Image]$Image,
        [int]$Size
    )
    $bmp = New-Object System.Drawing.Bitmap($Size, $Size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    try {
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        try {
            $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
            $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
            $g.Clear([System.Drawing.Color]::Transparent)
            $g.DrawImage($Image, 0, 0, $Size, $Size)
        }
        finally {
            $g.Dispose()
        }

        $ms = New-Object System.IO.MemoryStream
        try {
            $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
            return [Convert]::ToBase64String($ms.ToArray())
        }
        finally {
            $ms.Dispose()
        }
    }
    finally {
        $bmp.Dispose()
    }
}

function New-DefaultMacroIconPng {
    param (
        [string]$DestinationPath,
        [string]$GlyphName
    )
    $dir = Split-Path -Parent $DestinationPath
    if ($dir -and -not (Test-Path -LiteralPath $dir)) {
        New-Item -Path $dir -ItemType Directory -Force | Out-Null
    }

    $size = 1024
    $margin = 4
    $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    try {
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        try {
            $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
            $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
            $g.Clear([System.Drawing.Color]::Transparent)

            # Solid yellow circle (#ffcd50) with 4px margin
            $circleColor = [System.Drawing.Color]::FromArgb(255, 255, 205, 80)
            $circleBrush = New-Object System.Drawing.SolidBrush($circleColor)
            try {
                $g.FillEllipse($circleBrush, $margin, $margin, $size - (2 * $margin), $size - (2 * $margin))
            }
            finally {
                $circleBrush.Dispose()
            }

            # White line-art glyph (~42px stroke weight on 1024px canvas)
            $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 42)
            $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
            $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
            $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
            try {
                switch ($GlyphName) {
                    "clock" {
                        $g.DrawEllipse($pen, 240, 240, 544, 544)
                        $g.DrawLine($pen, 512, 512, 512, 340)
                        $g.DrawLine($pen, 512, 512, 650, 580)
                    }
                    "filter" {
                        $pts = [System.Drawing.PointF[]]@(
                            (New-Object System.Drawing.PointF(260, 310)),
                            (New-Object System.Drawing.PointF(764, 310)),
                            (New-Object System.Drawing.PointF(568, 540)),
                            (New-Object System.Drawing.PointF(568, 730)),
                            (New-Object System.Drawing.PointF(456, 680)),
                            (New-Object System.Drawing.PointF(456, 540)),
                            (New-Object System.Drawing.PointF(260, 310))
                        )
                        $g.DrawLines($pen, $pts)
                    }
                    "bolt" {
                        $pts = [System.Drawing.PointF[]]@(
                            (New-Object System.Drawing.PointF(560, 230)),
                            (New-Object System.Drawing.PointF(330, 545)),
                            (New-Object System.Drawing.PointF(500, 545)),
                            (New-Object System.Drawing.PointF(464, 794)),
                            (New-Object System.Drawing.PointF(694, 479)),
                            (New-Object System.Drawing.PointF(524, 479)),
                            (New-Object System.Drawing.PointF(560, 230))
                        )
                        $g.DrawLines($pen, $pts)
                    }
                    "check" {
                        $pts = [System.Drawing.PointF[]]@(
                            (New-Object System.Drawing.PointF(285, 535)),
                            (New-Object System.Drawing.PointF(445, 695)),
                            (New-Object System.Drawing.PointF(745, 345))
                        )
                        $g.DrawLines($pen, $pts)
                    }
                    "shield" {
                        $pts = [System.Drawing.PointF[]]@(
                            (New-Object System.Drawing.PointF(512, 230)),
                            (New-Object System.Drawing.PointF(740, 320)),
                            (New-Object System.Drawing.PointF(740, 520)),
                            (New-Object System.Drawing.PointF(512, 790)),
                            (New-Object System.Drawing.PointF(284, 520)),
                            (New-Object System.Drawing.PointF(284, 320)),
                            (New-Object System.Drawing.PointF(512, 230))
                        )
                        $g.DrawLines($pen, $pts)
                    }
                    "none" { }
                }
            }
            finally {
                $pen.Dispose()
            }
        }
        finally {
            $g.Dispose()
        }

        $fullDest = [System.IO.Path]::GetFullPath($DestinationPath)
        $bmp.Save($fullDest, [System.Drawing.Imaging.ImageFormat]::Png)
        return $fullDest
    }
    finally {
        $bmp.Dispose()
    }
}

$iconFile = if ($SourcePng) {
    (Resolve-Path -LiteralPath $SourcePng).Path
}
else {
    New-DefaultMacroIconPng -DestinationPath $OutputPng -GlyphName $Glyph
}

$img = [System.Drawing.Image]::FromFile($iconFile)
try {
    $b64Macro = New-ResizedBase64Png -Image $img -Size 171
    $b64Canvas = New-ResizedBase64Png -Image $img -Size 256
}
finally {
    $img.Dispose()
}

if ($MacroPath) {
    $resolvedMacro = (Resolve-Path -LiteralPath $MacroPath).Path
    $xml = New-Object System.Xml.XmlDocument
    $xml.PreserveWhitespace = $true
    $xml.Load($resolvedMacro)

    $runtimeProps = $xml.SelectSingleNode("/AlteryxDocument/Properties/RuntimeProperties")
    if (-not $runtimeProps) {
        throw "Could not find /AlteryxDocument/Properties/RuntimeProperties in $resolvedMacro"
    }

    $stdNode = $runtimeProps.SelectSingleNode("MacroImageStd")
    if ($stdNode) {
        [void]$runtimeProps.RemoveChild($stdNode)
    }

    $imgNode = $runtimeProps.SelectSingleNode("MacroImage")
    if (-not $imgNode) {
        $imgNode = $xml.CreateElement("MacroImage")
        [void]$runtimeProps.AppendChild($imgNode)
    }
    $imgNode.InnerText = $b64Macro

    if ($CanvasIconNodeId -gt 0) {
        $configNode = $xml.SelectSingleNode("/AlteryxDocument/Nodes/Node[@ToolID='$CanvasIconNodeId']/Properties/Configuration")
        if (-not $configNode) {
            throw "Could not find Node ToolID='$CanvasIconNodeId' Configuration in $resolvedMacro"
        }
        $bgNode = $configNode.SelectSingleNode("BG_Image")
        if (-not $bgNode) {
            $bgNode = $xml.CreateElement("BG_Image")
            [void]$configNode.AppendChild($bgNode)
        }
        $bgNode.InnerText = $b64Canvas
    }

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    $writerSettings = New-Object System.Xml.XmlWriterSettings
    $writerSettings.Encoding = $utf8NoBom
    $writerSettings.Indent = $false
    $writer = [System.Xml.XmlWriter]::Create($resolvedMacro, $writerSettings)
    try {
        $xml.Save($writer)
    }
    finally {
        $writer.Dispose()
    }

    Write-Output "Embedded 171x171 MacroImage into $resolvedMacro (source: $iconFile)"
    if ($CanvasIconNodeId -gt 0) {
        Write-Output "Embedded 256x256 BG_Image into Node ToolID=$CanvasIconNodeId"
    }
}
else {
    [PSCustomObject]@{
        IconPath        = $iconFile
        MacroImage171   = $b64Macro
        CanvasBGImage256 = $b64Canvas
    }
}
