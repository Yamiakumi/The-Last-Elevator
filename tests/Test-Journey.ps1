param([string]$Luau, [string]$BundleOnlyPath)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
if (-not $Luau) { $Luau = 'luau' }
$parts = @(
    'local Config = (function()'
    (Get-Content -LiteralPath (Join-Path $project 'src/shared/Config.luau') -Raw)
    'end)()'
    'local Rules = (function()'
    (Get-Content -LiteralPath (Join-Path $project 'src/server/JourneyRules.luau') -Raw)
    'end)()'
    'local function runMain(environment)'
    'local game, workspace, script, require, Enum, warn, task = environment.game, environment.workspace, environment.script, environment.require, environment.Enum, environment.warn, environment.task'
    'local Instance, Random, Vector3, CFrame, typeof, os = environment.Instance, environment.Random, environment.Vector3, environment.CFrame, environment.typeof, environment.os'
    (Get-Content -LiteralPath (Join-Path $project 'src/server/Main.server.luau') -Raw)
    'end'
    (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Journey.smoke.luau') -Raw)
)
if ($BundleOnlyPath) {
    Set-Content -LiteralPath $BundleOnlyPath -Value $parts -Encoding utf8
    return
}
$scriptFile = Join-Path ([System.IO.Path]::GetTempPath()) ("last-elevator-journey-" + [guid]::NewGuid().ToString('N') + '.luau')
try {
    Set-Content -LiteralPath $scriptFile -Value $parts -Encoding utf8
    & $Luau $scriptFile
    $result = $LASTEXITCODE
} finally {
    if (Test-Path -LiteralPath $scriptFile) { Remove-Item -LiteralPath $scriptFile }
}
exit $result
