$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$tempDirectory = Join-Path $projectRoot "temp/test"
$markdownPath = Join-Path $tempDirectory "weekly-report.md"
$payloadPath = Join-Path $tempDirectory "report-contents.json"
$configPath = Join-Path $tempDirectory "active-template.json"
$styledPath = Join-Path $tempDirectory "weekly-report-dingtalk.md"

[System.IO.Directory]::CreateDirectory($tempDirectory) | Out-Null
[System.IO.File]::WriteAllText(
    $markdownPath,
    "# Metadata`n`n" +
        "## 1: Test Report`n`n" +
        "### Project introduction`n" +
        [string][char]0x5468 + [string][char]0x62A5 + " UTF-8 content.`n`n" +
        "### Update content`n" +
        "Completed direct-write preview.`n`n" +
        "### Current status`n" +
        "Verified.`n`n" +
        "### Core value`n" +
        "Avoid clipboard overwrite.",
    [System.Text.UTF8Encoding]::new($false)
)

& (Join-Path $projectRoot "scripts/New-DingTalkReportPayload.ps1") `
    -MarkdownPath $markdownPath `
    -FieldKey "weekly_report" `
    -OutputPath $payloadPath | Out-Null

$payload = Get-Content -LiteralPath $payloadPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ($payload.Count -ne 1) {
    throw "Expected one report content item."
}
if ($payload[0].key -ne "weekly_report") {
    throw "Unexpected report field key."
}
if ($payload[0].contentType -ne "markdown") {
    throw "Unexpected content type."
}
if ($payload[0].content -notmatch ([string][char]0x5468 + [string][char]0x62A5)) {
    throw "UTF-8 report content was not preserved."
}

& (Join-Path $projectRoot "scripts/Submit-DingTalkReport.ps1") `
    -TemplateId "MOCK_TEMPLATE" `
    -ContentsFile $payloadPath `
    -ToUserIds "mock-user"

if ($LASTEXITCODE -ne 0) {
    throw "DWS dry-run failed."
}

try {
    & (Join-Path $projectRoot "scripts/Submit-DingTalkReport.ps1") `
        -TemplateId "MOCK_TEMPLATE" `
        -ContentsFile $payloadPath `
        -ToUserIds "mock-user" `
        -Submit `
        -ErrorAction Stop
    throw "Submission guard did not block the request."
}
catch {
    if ($_.Exception.Message -notmatch "Submission blocked") {
        throw
    }
}

$config = [ordered]@{
    templateName = "Mock Weekly Report"
    templateId = "MOCK_TEMPLATE"
    mainFieldName = "weekly_report"
    fields = @(
        [ordered]@{ name = "weekly_report"; sort = "1"; type = "1" },
        [ordered]@{ name = "summary"; sort = "2"; type = "1" }
    )
}
[System.IO.File]::WriteAllText(
    $configPath,
    (ConvertTo-Json -InputObject $config -Depth 8),
    [System.Text.UTF8Encoding]::new($false)
)

& (Join-Path $projectRoot "scripts/New-DingTalkWeeklyReportContents.ps1") `
    -ReportPath $markdownPath `
    -ConfigPath $configPath `
    -OutputPath $payloadPath `
    -StyledMarkdownPath $styledPath | Out-Null

$styledContent = Get-Content -LiteralPath $styledPath -Raw -Encoding UTF8
foreach ($color in @("#FCC102", "#C5DFB4", "#BDD8EE", "#D9C2E9", "#93C47D")) {
    if ($styledContent -notmatch [regex]::Escape($color)) {
        throw "Expected DingTalk style color was not generated: $color"
    }
}

$weeklyPayload = Get-Content -LiteralPath $payloadPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ($weeklyPayload.Count -ne 2 -or $weeklyPayload[0].key -ne "weekly_report") {
    throw "Template field payload was not generated correctly."
}
if ($weeklyPayload[0].content -notmatch "#FCC102") {
    throw "Styled content was not assigned to the main field."
}
if (-not [string]::IsNullOrEmpty($weeklyPayload[1].content)) {
    throw "Non-main fields must remain empty unless explicitly populated."
}

& (Join-Path $projectRoot "scripts/Invoke-DingTalkWeeklyReport.ps1") `
    -ReportPath $markdownPath `
    -ConfigPath $configPath `
    -ToUserIds "mock-user"
if ($LASTEXITCODE -ne 0) {
    throw "End-to-end weekly report dry-run failed."
}

Write-Output "Payload and dry-run test passed."
