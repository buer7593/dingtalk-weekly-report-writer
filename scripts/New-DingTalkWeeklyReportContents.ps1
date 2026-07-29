param(
    [Parameter(Mandatory = $true)]
    [string]$ReportPath,

    [string]$ConfigPath = "",

    [string]$OutputPath = "",

    [string]$StyledMarkdownPath = "",

    [string]$DiagnosticPath = ""
)

$ErrorActionPreference = "Stop"

function Write-DiagnosticCheckpoint {
    param([string]$Name)

    if (-not [string]::IsNullOrWhiteSpace($DiagnosticPath)) {
        $line = "{0:o} {1}{2}" -f [DateTime]::Now, $Name, [Environment]::NewLine
        [System.IO.File]::AppendAllText($DiagnosticPath, $line, [System.Text.UTF8Encoding]::new($false))
    }
}

$projectRoot = Split-Path -Parent $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($ConfigPath)) {
    $ConfigPath = Join-Path $projectRoot "auth/active-template.json"
}
if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $OutputPath = Join-Path $projectRoot "temp/report-contents.json"
}
if ([string]::IsNullOrWhiteSpace($StyledMarkdownPath)) {
    $StyledMarkdownPath = Join-Path $projectRoot "temp/weekly-report-dingtalk.md"
}
if (-not (Test-Path -LiteralPath $ConfigPath -PathType Leaf)) {
    throw "DingTalk template config not found. Run Initialize-DingTalkWeeklyReport.ps1 first."
}
if (-not [string]::IsNullOrWhiteSpace($DiagnosticPath)) {
    $diagnosticDirectory = Split-Path -Parent $DiagnosticPath
    [System.IO.Directory]::CreateDirectory($diagnosticDirectory) | Out-Null
    [System.IO.File]::WriteAllText($DiagnosticPath, "", [System.Text.UTF8Encoding]::new($false))
}

$config = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ([string]::IsNullOrWhiteSpace($config.templateId) -or @($config.fields).Count -eq 0) {
    throw "DingTalk template config is incomplete."
}
Write-DiagnosticCheckpoint "config-loaded"

& (Join-Path $PSScriptRoot "Convert-WeeklyReportToDingTalkMarkdown.ps1") `
    -ReportPath $ReportPath `
    -OutputPath $StyledMarkdownPath | Out-Null
Write-DiagnosticCheckpoint "markdown-converted"

$styledContent = Get-Content -LiteralPath $StyledMarkdownPath -Raw -Encoding UTF8
Write-DiagnosticCheckpoint "markdown-loaded"
$items = [System.Collections.Generic.List[System.Collections.Generic.Dictionary[string,string]]]::new()
$mainFieldAssigned = $false
foreach ($field in $config.fields) {
    $content = ""
    if ($field.name -eq $config.mainFieldName) {
        $content = $styledContent
        $mainFieldAssigned = -not [string]::IsNullOrWhiteSpace($content)
    }

    $item = [System.Collections.Generic.Dictionary[string,string]]::new()
    $item.Add("key", [string]$field.name)
    $item.Add("sort", [string]$field.sort)
    $item.Add("content", [string]$content)
    $item.Add("contentType", "markdown")
    $item.Add("type", [string]$field.type)
    [void]$items.Add($item)
}
Write-DiagnosticCheckpoint "fields-built"

if (-not $mainFieldAssigned) {
    throw "Styled weekly report was not assigned to the main template field."
}
Write-DiagnosticCheckpoint "main-field-validated"

$outputDirectory = Split-Path -Parent $OutputPath
[System.IO.Directory]::CreateDirectory($outputDirectory) | Out-Null
Write-DiagnosticCheckpoint "output-directory-ready"
Add-Type -AssemblyName System.Web.Extensions
$serializer = New-Object System.Web.Script.Serialization.JavaScriptSerializer
$serializer.MaxJsonLength = 10485760
$json = $serializer.Serialize($items)
Write-DiagnosticCheckpoint "json-serialized"
[System.IO.File]::WriteAllText($OutputPath, $json, [System.Text.UTF8Encoding]::new($false))
Write-DiagnosticCheckpoint "payload-written"

Write-Output $OutputPath
