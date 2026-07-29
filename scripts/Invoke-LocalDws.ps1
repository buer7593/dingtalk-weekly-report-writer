param(
    [Parameter(Mandatory = $true, ValueFromRemainingArguments = $true)]
    [string[]]$DwsArguments
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$dwsCommand = Join-Path $projectRoot "node_modules/.bin/dws.cmd"

if (-not (Test-Path -LiteralPath $dwsCommand)) {
    throw "DingTalk Workspace CLI is not installed. Run npm install in $projectRoot."
}

& $dwsCommand @DwsArguments
exit $LASTEXITCODE
