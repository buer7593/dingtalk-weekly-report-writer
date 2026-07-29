param(
    [string]$TemplateName = "",

    [string]$MainFieldName = "",

    [string]$Profile = "",

    [string]$OutputPath = ""
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$invokeDws = Join-Path $PSScriptRoot "Invoke-LocalDws.ps1"

if ([string]::IsNullOrWhiteSpace($TemplateName)) {
    $TemplateName = -join ([char[]](26678, 20113, 38401, 32654, 26415, 21608, 25253))
}
if ([string]::IsNullOrWhiteSpace($MainFieldName)) {
    $MainFieldName = -join ([char[]](26412, 21608, 24037, 20316, 20869, 23481))
}
if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $OutputPath = Join-Path $projectRoot "auth/active-template.json"
}

$profileArgs = @()
if (-not [string]::IsNullOrWhiteSpace($Profile)) {
    $profileArgs = @("--profile", $Profile)
}

$json = (& $invokeDws @profileArgs report template get --name $TemplateName --format json) -join [Environment]::NewLine
if ($LASTEXITCODE -ne 0) {
    throw "Failed to read DingTalk report template."
}

$response = $json | ConvertFrom-Json
if (-not $response.success -or $response.result.report_template_name -ne $TemplateName) {
    throw "DingTalk report template did not match the requested name."
}

$fields = @(
    $response.result.report_template_fields | ForEach-Object {
        [ordered]@{
            name = $_.field_name
            sort = [string]$_.field_sort
            type = [string]$_.field_type
        }
    }
)

if (-not ($fields | Where-Object { $_.name -eq $MainFieldName })) {
    throw "Main report field was not found in the selected template."
}

$config = [ordered]@{
    templateName = $response.result.report_template_name
    templateId = $response.result.report_template_id
    mainFieldName = $MainFieldName
    fields = $fields
}

$outputDirectory = Split-Path -Parent $OutputPath
[System.IO.Directory]::CreateDirectory($outputDirectory) | Out-Null
$configJson = ConvertTo-Json -InputObject $config -Depth 8
[System.IO.File]::WriteAllText($OutputPath, $configJson, [System.Text.UTF8Encoding]::new($false))

Write-Output "Template configured: $TemplateName"
Write-Output "Config: $OutputPath"
