param(
    [Parameter(Mandatory = $true)]
    [string]$ReportPath,

    [string]$OutputPath = ""
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $ReportPath -PathType Leaf)) {
    throw "Weekly report source not found: $ReportPath"
}

$projectRoot = Split-Path -Parent $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $OutputPath = Join-Path $projectRoot "temp/weekly-report-dingtalk.md"
}

$colors = @(
    "#C5DFB4",
    "#BDD8EE",
    "#D9C2E9",
    "#93C47D"
)
$titleColor = "#FCC102"
$paragraphs = [System.Collections.Generic.List[string]]::new()
$leadText = -join ([char[]](26412, 21608, 24037, 20316, 20869, 23481, 65306))
$paragraphs.Add($leadText)

$sectionIndex = -1
$mainTitleCount = 0
foreach ($line in (Get-Content -LiteralPath $ReportPath -Encoding UTF8)) {
    if ($line -match "^##\s+(.+)$") {
        $mainTitleCount++
        $sectionIndex = -1
        $text = [System.Net.WebUtility]::HtmlEncode($Matches[1].Trim())
        $paragraphs.Add("<span style=`"background-color: $titleColor;`">**$text**</span>")
        continue
    }

    if ($line -match "^###\s+(.+)$") {
        $sectionIndex++
        if ($sectionIndex -ge $colors.Count) {
            throw "Weekly report contains more than four sections under a project."
        }

        $heading = $Matches[1].Trim().TrimEnd([char]65306, [char]58)
        $heading = [System.Net.WebUtility]::HtmlEncode($heading + [char]65306)
        $color = $colors[$sectionIndex]
        $paragraphs.Add("<span style=`"background-color: $color;`">**$heading**</span>")
        continue
    }

    if ([string]::IsNullOrWhiteSpace($line) -or $sectionIndex -lt 0) {
        continue
    }

    $text = $line.Replace([string][char]96, "").Trim()
    $text = [System.Net.WebUtility]::HtmlEncode($text)
    $color = $colors[$sectionIndex]
    $paragraphs.Add("<span style=`"background-color: $color;`">**$text**</span>")
}

if ($mainTitleCount -eq 0) {
    throw "Weekly report must contain at least one level-two project heading."
}

$outputDirectory = Split-Path -Parent $OutputPath
[System.IO.Directory]::CreateDirectory($outputDirectory) | Out-Null
$content = $paragraphs -join ([Environment]::NewLine + [Environment]::NewLine)
[System.IO.File]::WriteAllText($OutputPath, $content, [System.Text.UTF8Encoding]::new($false))

Write-Output $OutputPath
