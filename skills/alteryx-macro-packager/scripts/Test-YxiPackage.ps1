<#
.SYNOPSIS
    Verifies a built Alteryx .yxi Tool Installer archive against the alteryx-macro-packager checklist.

.DESCRIPTION
    Opens the .yxi file as a ZIP archive and validates:
      1. config.xml contains expected Name, CategoryName, ToolVersion, Author, Description, and Icon=icon.png.
      2. icon.png exists at the archive root.
      3. <Name_With_Underscores>_<Major>_<Minor>_<Patch>/<Macro Name>.yxmc exists and populates <Properties><MetaInfo><Example> (<Description> and <File>).
      4. Localized Samples/{de,en,es,fr,it,ja,pt,xx,zh}/02 Learn_one_tool_at_a_time/<CategoryName>/*.yxmd exist, match <Example><File>, and reference the versioned macro path.
      5. No .github, .git, .md, .bak, or Resources/ files leaked into the archive.

.PARAMETER YxiPath
    Path to the generated .yxi package.

.PARAMETER ExpectedName
    Expected tool name in config.xml (e.g., "Time Gate").

.PARAMETER ExpectedVersion
    Expected semantic version in config.xml (e.g., "1.0.0").

.PARAMETER ExpectedCategory
    Optional expected CategoryName in config.xml (e.g., "Laboratory").

.PARAMETER ExpectedMacroFile
    Optional expected macro filename (defaults to "<ExpectedName>.yxmc").
#>
[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string]$YxiPath,

    [Parameter(Mandatory = $true)]
    [string]$ExpectedName,

    [Parameter(Mandatory = $true)]
    [string]$ExpectedVersion,

    [Parameter(Mandatory = $false)]
    [string]$ExpectedCategory,

    [Parameter(Mandatory = $false)]
    [string]$ExpectedMacroFile
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.IO.Compression.FileSystem

$resolvedYxi = (Resolve-Path -LiteralPath $YxiPath).Path
if (-not $ExpectedMacroFile) {
    $ExpectedMacroFile = "$ExpectedName.yxmc"
}

$versionSlug = ($ExpectedName -replace '\s+', '_') + '_' + ($ExpectedVersion -replace '\.', '_')
$expectedMacroEntry = "$versionSlug/$ExpectedMacroFile"
$expectedMacroBackslash = "$versionSlug\$ExpectedMacroFile"
$requiredLocales = @("de", "en", "es", "fr", "it", "ja", "pt", "xx", "zh")

$failures = New-Object System.Collections.Generic.List[string]
$passes   = New-Object System.Collections.Generic.List[string]

$zip = [System.IO.Compression.ZipFile]::OpenRead($resolvedYxi)
try {
    $entries = @($zip.Entries | ForEach-Object { $_.FullName -replace '\\', '/' })

    # 1. config.xml validation
    $configEntry = $zip.Entries | Where-Object { ($_.FullName -replace '\\', '/') -ieq 'config.xml' } | Select-Object -First 1
    if (-not $configEntry) {
        $failures.Add("Missing config.xml at archive root.")
    }
    else {
        $reader = New-Object System.IO.StreamReader($configEntry.Open())
        try {
            [xml]$cfg = $reader.ReadToEnd()
        }
        finally {
            $reader.Dispose()
        }

        $meta = $cfg.AlteryxJavaScriptPlugin.Properties.MetaInfo
        if (-not $meta) {
            $failures.Add("config.xml is missing Properties/MetaInfo.")
        }
        else {
            if ($meta.Name -ne $ExpectedName) {
                $failures.Add("config.xml Name '$($meta.Name)' does not match expected '$ExpectedName'.")
            }
            if ($meta.ToolVersion -ne $ExpectedVersion) {
                $failures.Add("config.xml ToolVersion '$($meta.ToolVersion)' does not match expected '$ExpectedVersion'.")
            }
            if ($ExpectedCategory -and $meta.CategoryName -ne $ExpectedCategory) {
                $failures.Add("config.xml CategoryName '$($meta.CategoryName)' does not match expected '$ExpectedCategory'.")
            }
            if ($meta.Icon -ne "icon.png") {
                $failures.Add("config.xml Icon '$($meta.Icon)' must be 'icon.png'.")
            }
            if ([string]::IsNullOrWhiteSpace($meta.Author)) {
                $failures.Add("config.xml Author is empty.")
            }
            if ([string]::IsNullOrWhiteSpace($meta.Description)) {
                $failures.Add("config.xml Description is empty.")
            }
            if ($failures.Count -eq 0) {
                $passes.Add("config.xml metadata verified ($ExpectedName v$ExpectedVersion).")
            }
        }
    }

    $effectiveCategory = $ExpectedCategory
    if (-not $effectiveCategory -and $configEntry -and $meta -and -not [string]::IsNullOrWhiteSpace($meta.CategoryName)) {
        $effectiveCategory = $meta.CategoryName
    }

    # 2. Root icon.png
    if ($entries -contains "icon.png") {
        $passes.Add("Root icon.png present.")
    }
    else {
        $failures.Add("Missing icon.png at archive root.")
    }

    # 3. Versioned macro file & <Example> metadata
    $exampleRelForward = $null
    $macroEntry = $zip.Entries | Where-Object { ($_.FullName -replace '\\', '/') -eq $expectedMacroEntry } | Select-Object -First 1
    if (-not $macroEntry) {
        $failures.Add("Missing versioned macro entry: $expectedMacroEntry")
    }
    else {
        $passes.Add("Versioned macro present: $expectedMacroEntry")

        $macroReader = New-Object System.IO.StreamReader($macroEntry.Open())
        try {
            [xml]$macroXml = $macroReader.ReadToEnd()
        }
        finally {
            $macroReader.Dispose()
        }

        $exampleNode     = $macroXml.SelectSingleNode('/AlteryxDocument/Properties/MetaInfo/Example')
        $exampleDescNode = if ($exampleNode) { $exampleNode.SelectSingleNode('Description') } else { $null }
        $exampleFileNode = if ($exampleNode) { $exampleNode.SelectSingleNode('File') } else { $null }
        $exampleDesc     = if ($exampleDescNode) { $exampleDescNode.InnerText } else { $null }
        $exampleFile     = if ($exampleFileNode) { $exampleFileNode.InnerText } else { $null }

        $exampleOk = $true
        if ([string]::IsNullOrWhiteSpace($exampleDesc)) {
            $failures.Add("Macro '$expectedMacroEntry' is missing <Properties><MetaInfo><Example><Description>.")
            $exampleOk = $false
        }
        if ([string]::IsNullOrWhiteSpace($exampleFile)) {
            $failures.Add("Macro '$expectedMacroEntry' is missing <Properties><MetaInfo><Example><File>.")
            $exampleOk = $false
        }
        else {
            if ($exampleFile -notmatch '\.yxmd$') {
                $failures.Add("Macro <Example><File> '$exampleFile' must point to a .yxmd workflow.")
                $exampleOk = $false
            }
            if ($effectiveCategory -and ($exampleFile -notlike "$effectiveCategory\*")) {
                $failures.Add("Macro <Example><File> '$exampleFile' must start with '$effectiveCategory\'.")
                $exampleOk = $false
            }
            $exampleRelForward = $exampleFile -replace '\\', '/'
        }

        if ($exampleOk) {
            $passes.Add("Macro <Example> link verified ('$exampleDesc' -> '$exampleFile').")
        }
    }

    # 4. Localized Samples under 02 Learn_one_tool_at_a_time and macro reference check
    $missingLocales = New-Object System.Collections.Generic.List[string]
    $enSampleEntry  = $null

    foreach ($loc in $requiredLocales) {
        if ($exampleRelForward) {
            $expectedSamplePath = "Samples/$loc/02 Learn_one_tool_at_a_time/$exampleRelForward"
            $matchedEntry = $zip.Entries | Where-Object { ($_.FullName -replace '\\', '/') -eq $expectedSamplePath } | Select-Object -First 1
        }
        else {
            $categoryPattern = if ($effectiveCategory) { [regex]::Escape($effectiveCategory) } else { '[^/]+' }
            $pattern = "^Samples/$loc/02 Learn_one_tool_at_a_time/$categoryPattern/.+\.yxmd$"
            $matchedEntry = $zip.Entries | Where-Object { ($_.FullName -replace '\\', '/') -match $pattern } | Select-Object -First 1
        }

        if (-not $matchedEntry) {
            $missingLocales.Add($loc)
        }
        elseif ($loc -eq "en") {
            $enSampleEntry = $matchedEntry
        }
    }

    if ($missingLocales.Count -gt 0) {
        if ($exampleRelForward) {
            $failures.Add("Missing sample workflow '02 Learn_one_tool_at_a_time/$exampleRelForward' for locales: $($missingLocales -join ', ')")
        }
        else {
            $failures.Add("Missing sample workflow under '02 Learn_one_tool_at_a_time' for locales: $($missingLocales -join ', ')")
        }
    }
    else {
        $passes.Add("All 9 localized Samples/{locale}/02 Learn_one_tool_at_a_time entries present.")
        if ($enSampleEntry) {
            $sr = New-Object System.IO.StreamReader($enSampleEntry.Open())
            try {
                $sampleXml = $sr.ReadToEnd()
            }
            finally {
                $sr.Dispose()
            }
            if ($sampleXml -like "*Macro=`"$expectedMacroBackslash`"*") {
                $passes.Add("English sample workflow references '$expectedMacroBackslash'.")
            }
            else {
                $failures.Add("English sample workflow does not reference Macro=`"$expectedMacroBackslash`".")
            }
        }
    }

    # 5. Leak check
    $leaked = @($entries | Where-Object {
        $_ -match '(^|/)\.git(/|$)' -or
        $_ -match '(^|/)\.github(/|$)' -or
        $_ -match '(^|/)Resources(/|$)' -or
        $_ -match '\.md$' -or
        $_ -match '\.bak$'
    })

    if ($leaked.Count -gt 0) {
        $failures.Add("Leaked non-package files detected: $($leaked -join ', ')")
    }
    else {
        $passes.Add("No .github, .git, .md, .bak, or Resources/ files leaked into archive.")
    }
}
finally {
    $zip.Dispose()
}

foreach ($p in $passes) {
    Write-Output "[PASS] $p"
}
foreach ($f in $failures) {
    Write-Output "[FAIL] $f"
}

if ($failures.Count -gt 0) {
    exit 1
}
Write-Output "YXI verification passed."
exit 0
