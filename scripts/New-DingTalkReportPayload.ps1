param(
    [Parameter(Mandatory = $true)]
    [string]$MarkdownPath,

    [Parameter(Mandatory = $true)]
    [string]$FieldKey,

    [string]$ContentType = "markdown",

    [string]$FieldType = "1",

    [int]$Sort = 0,

    [string]$OutputPath = ""
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $MarkdownPath -PathType Leaf)) {
    throw "Markdown source not found: $MarkdownPath"
}

$projectRoot = Split-Path -Parent $PSScriptRoot
$content = Get-Content -LiteralPath $MarkdownPath -Raw -Encoding UTF8
if ([string]::IsNullOrWhiteSpace($content)) {
    throw "Markdown source is empty."
}

$item = [ordered]@{
    key = $FieldKey
    sort = [string]$Sort
    content = $content.Trim()
    contentType = $ContentType
    type = $FieldType
}

$json = ConvertTo-Json -InputObject @($item) -Depth 8

if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $OutputPath = Join-Path $projectRoot "temp/report-contents.json"
}

$outputDirectory = Split-Path -Parent $OutputPath
[System.IO.Directory]::CreateDirectory($outputDirectory) | Out-Null
[System.IO.File]::WriteAllText($OutputPath, $json, [System.Text.UTF8Encoding]::new($false))

Write-Output $OutputPath
