param(
    [Parameter(Mandatory = $true)]
    [string]$TemplateId,

    [Parameter(Mandatory = $true)]
    [string]$ContentsFile,

    [Parameter(Mandatory = $true)]
    [string]$ToUserIds,

    [string]$Profile = "",

    [switch]$Submit,

    [string]$ConfirmText = ""
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $ContentsFile -PathType Leaf)) {
    throw "Report contents file not found: $ContentsFile"
}

$contentsJson = Get-Content -LiteralPath $ContentsFile -Raw -Encoding UTF8
$contents = $contentsJson | ConvertFrom-Json
if ($null -eq $contents -or @($contents).Count -eq 0) {
    throw "Report contents file must contain a non-empty JSON array."
}

if ($Submit -and $ConfirmText -cne "CONFIRM_CREATE_DINGTALK_REPORT") {
    throw "Submission blocked. Use the exact confirmation text after the final preview is approved."
}

$invokeDws = Join-Path $PSScriptRoot "Invoke-LocalDws.ps1"
$profileArgs = @()
if (-not [string]::IsNullOrWhiteSpace($Profile)) {
    $profileArgs = @("--profile", $Profile)
}

$arguments = @(
    "report", "entry", "submit",
    "--template-id", $TemplateId,
    "--contents-file", $ContentsFile,
    "--to-user-ids", $ToUserIds,
    "--format", "json"
)

if ($Submit) {
    $arguments += "--yes"
}
else {
    $arguments += "--dry-run"
}

& $invokeDws @profileArgs @arguments
exit $LASTEXITCODE
