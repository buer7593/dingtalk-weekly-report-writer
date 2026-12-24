param(
    [Parameter(Mandatory = $true)]
    [string]$TemplateId,

    [Parameter(Mandatory = $true)]
    [string]$ContentsFile,

    [Parameter(Mandatory = $true)]
    [string]$UserId,

    [string]$ToUserIds = "",
    [string]$DdFrom = "dws-draft",
    [switch]$Save,
    [string]$ConfirmText = ""
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
if (-not (Test-Path -LiteralPath $ContentsFile -PathType Leaf)) {
    throw "Contents file not found: $ContentsFile"
}

$contents = @(Get-Content -LiteralPath $ContentsFile -Raw -Encoding UTF8 | ConvertFrom-Json)
if ($contents.Count -eq 0) {
    throw "Contents must be a non-empty JSON array."
}

if ([string]::IsNullOrWhiteSpace($ToUserIds)) {
    $ToUserIds = $UserId
}

$toUsers = @($ToUserIds -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($toUsers.Count -eq 0) {
    throw "At least one recipient user ID is required."
}

if ($Save -and $ConfirmText -cne "CONFIRM_SAVE_DINGTALK_DRAFT") {
    throw "Saving is blocked. Use the exact confirmation text after reviewing the dry-run."
}

if ($Save -and [string]::IsNullOrWhiteSpace([Environment]::GetEnvironmentVariable("DWS_CLIENT_SECRET"))) {
    throw "DWS_CLIENT_SECRET is not configured. The official savecontent API requires an enterprise AppSecret; the normal OAuth profile cannot be used for raw API calls."
}

$request = [ordered]@{
    create_report_param = [ordered]@{
        contents = $contents
        template_id = $TemplateId
        to_userids = $toUsers
        to_chat = $false
        dd_from = $DdFrom
        userid = $UserId
    }
}

$requestPath = Join-Path $projectRoot "temp/report-savecontent-request.json"
$requestJson = $request | ConvertTo-Json -Depth 12 -Compress
[System.IO.Directory]::CreateDirectory((Split-Path -Parent $requestPath)) | Out-Null
[System.IO.File]::WriteAllText($requestPath, $requestJson, [System.Text.UTF8Encoding]::new($false))

Push-Location $projectRoot
try {
    $args = @(
        "api", "POST", "https://oapi.dingtalk.com/topapi/report/savecontent",
        "--data", "@temp/report-savecontent-request.json",
        "--format", "json"
    )
    if (-not $Save) {
        $args += "--dry-run"
    }
    & (Join-Path $projectRoot "node_modules/.bin/dws.cmd") @args
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
