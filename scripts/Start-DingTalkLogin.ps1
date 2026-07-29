param(
    [switch]$Device,

    [string]$Profile = ""
)

$ErrorActionPreference = "Stop"

$invokeDws = Join-Path $PSScriptRoot "Invoke-LocalDws.ps1"
$arguments = @("auth", "login")

if ($Device) {
    $arguments += "--device"
}
if (-not [string]::IsNullOrWhiteSpace($Profile)) {
    $arguments += @("--profile", $Profile)
}

& $invokeDws @arguments
exit $LASTEXITCODE
