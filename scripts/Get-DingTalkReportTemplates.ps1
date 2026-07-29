param(
    [string]$Profile = ""
)

$ErrorActionPreference = "Stop"

$invokeDws = Join-Path $PSScriptRoot "Invoke-LocalDws.ps1"
$profileArgs = @()
if (-not [string]::IsNullOrWhiteSpace($Profile)) {
    $profileArgs = @("--profile", $Profile)
}

& $invokeDws @profileArgs report template list --format pretty
exit $LASTEXITCODE
