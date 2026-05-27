$ErrorActionPreference = "Stop"

function ConvertFrom-Codepoints {
    param([int[]] $Codepoints)

    -join ($Codepoints | ForEach-Object { [char]$_ })
}

$dashboardFileName = (ConvertFrom-Codepoints @(0xCD9C, 0xC7A5, 0xADDC, 0xC815)) + "_" + (ConvertFrom-Codepoints @(0xB300, 0xC2DC, 0xBCF4, 0xB4DC)) + ".html"
$dashboardPath = Join-Path $PSScriptRoot $dashboardFileName

if (-not (Test-Path -LiteralPath $dashboardPath)) {
    throw "Dashboard file not found: $dashboardPath"
}

$html = Get-Content -LiteralPath $dashboardPath -Raw -Encoding UTF8

$dashboardTitle = "LIG D&amp;A " + (ConvertFrom-Codepoints @(0xCD9C, 0xC7A5, 0x0020, 0xAD00, 0xB9AC, 0x0020, 0xADDC, 0xC815))
$effectiveDate = "2025" + (ConvertFrom-Codepoints @(0xB144, 0x0020)) + "4" + (ConvertFrom-Codepoints @(0xC6D4, 0x0020)) + "1" + (ConvertFrom-Codepoints @(0xC77C))
$checklist = ConvertFrom-Codepoints @(0xCD9C, 0xC7A5, 0x0020, 0xC804, 0x0020, 0xCCB4, 0xD06C, 0xB9AC, 0xC2A4, 0xD2B8)
$sectionNav = ConvertFrom-Codepoints @(0xADDC, 0xC815, 0x0020, 0xC139, 0xC158, 0x0020, 0xD0D0, 0xC0C9)
$risk = ConvertFrom-Codepoints @(0xC8FC, 0xC758, 0x0020, 0xBC0F, 0x0020, 0xB9AC, 0xC2A4, 0xD06C)
$quickFind = ConvertFrom-Codepoints @(0xBE60, 0xB978, 0x0020, 0xCC3E, 0xAE30)
$employees = ConvertFrom-Codepoints @(0xC815, 0xADDC, 0xC9C1, 0x00B7, 0xACC4, 0xC57D, 0xC9C1, 0x0020, 0xC784, 0xC9C1, 0xC6D0)

$requiredSnippets = @(
    "<!doctype html>",
    $dashboardTitle,
    "LIG-DNA-HR-2025-003",
    "v3.2",
    $effectiveDate,
    $checklist,
    $sectionNav,
    $risk,
    $quickFind,
    $employees
)

foreach ($snippet in $requiredSnippets) {
    if ($html -notlike "*$snippet*") {
        throw "Missing expected snippet: $snippet"
    }
}

if ($html -notmatch '<meta\s+name="viewport"') {
    throw "Missing responsive viewport meta tag"
}

if ($html -notmatch 'grid-template-columns') {
    throw "Dashboard layout should use responsive CSS grid"
}

Write-Host "Dashboard smoke test passed"
