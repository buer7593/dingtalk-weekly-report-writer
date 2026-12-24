param(
    [Parameter(Mandatory = $true)]
    [string]$ReportPath,

    [string]$ConfigPath = "",

    [string]$Profile = "",

    [Parameter(Mandatory = $true)]
    [string]$ToUserIds,

    [switch]$Submit,

    [string]$ConfirmText = ""
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($ConfigPath)) {
    $ConfigPath = Join-Path $projectRoot "auth/active-template.json"
}
if (-not (Test-Path -LiteralPath $ConfigPath -PathType Leaf)) {
    throw "DingTalk template config not found. Run Initialize-DingTalkWeeklyReport.ps1 first."
}

$config = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
$contentsPath = Join-Path $projectRoot "temp/report-contents.json"

& (Join-Path $PSScriptRoot "New-DingTalkWeeklyReportContents.ps1") `
    -ReportPath $ReportPath `
    -ConfigPath $ConfigPath `
    -OutputPath $contentsPath | Out-Null

$submitArgs = @{
    TemplateId = $config.templateId
    ContentsFile = $contentsPath
    ToUserIds = $ToUserIds
    Profile = $Profile
}
if ($Submit) {
    $submitArgs.Submit = $true
    $submitArgs.ConfirmText = $ConfirmText
}

& (Join-Path $PSScriptRoot "Submit-DingTalkReport.ps1") @submitArgs
exit $LASTEXITCODE
