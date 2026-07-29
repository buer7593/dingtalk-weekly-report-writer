param(
    [Parameter(Mandatory = $true)]
    [string]$TemplateName,

    [string]$Profile = "",

    [string]$OutputPath = ""
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$invokeDws = Join-Path $PSScriptRoot "Invoke-LocalDws.ps1"
$profileArgs = @()
if (-not [string]::IsNullOrWhiteSpace($Profile)) {
    $profileArgs = @("--profile", $Profile)
}

$json = (& $invokeDws @profileArgs report template get --name $TemplateName --format json) -join [Environment]::NewLine
if ($LASTEXITCODE -ne 0) {
    throw "Failed to read DingTalk report template."
}

[void]($json | ConvertFrom-Json)

if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $safeName = $TemplateName -replace '[\\/:*?"<>|]', "_"
    $OutputPath = Join-Path $projectRoot "temp/template-$safeName.json"
}

$outputDirectory = Split-Path -Parent $OutputPath
[System.IO.Directory]::CreateDirectory($outputDirectory) | Out-Null
[System.IO.File]::WriteAllText($OutputPath, $json, [System.Text.UTF8Encoding]::new($false))

Write-Output $OutputPath
