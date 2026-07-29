param(
    [string]$Profile = ""
)

$ErrorActionPreference = "Stop"

$invokeDws = Join-Path $PSScriptRoot "Invoke-LocalDws.ps1"
$profileArgs = @()
if (-not [string]::IsNullOrWhiteSpace($Profile)) {
    $profileArgs = @("--profile", $Profile)
}

Write-Output "=== DWS version ==="
& $invokeDws --version

Write-Output "=== Authentication ==="
& $invokeDws @profileArgs auth status --format json

Write-Output "=== Profiles ==="
& $invokeDws @profileArgs profile list --format json
