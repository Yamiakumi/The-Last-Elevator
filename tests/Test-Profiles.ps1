param([string]$Luau, [string]$BundleOnlyPath)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
if (-not $Luau) { $Luau = Join-Path $project '.tools/luau/luau.exe' }
$modulePaths = [ordered]@{
    Catalog = 'src/shared/Catalog.luau'
    Config = 'src/shared/Config.luau'
    ProfileStore = 'src/server/ProfileStore.luau'
    PurchasesConfig = 'src/server/PurchasesConfig.luau'
    Purchases = 'src/server/Purchases.luau'
    Profiles = 'src/server/Profiles.luau'
}
$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add('local factories = {')
foreach ($entry in $modulePaths.GetEnumerator()) {
    $lines.Add($entry.Key + ' = function(environment)')
    $lines.Add('local game, workspace, script, require, Enum, Color3, warn, task = environment.game, environment.workspace, environment.script, environment.require, environment.Enum, environment.Color3, environment.warn, environment.task')
    $lines.Add((Get-Content -LiteralPath (Join-Path $project $entry.Value) -Raw))
    $lines.Add('end,')
}
$lines.Add('}')
$lines.Add((Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Profiles.smoke.luau') -Raw))
if ($BundleOnlyPath) {
    Set-Content -LiteralPath $BundleOnlyPath -Value $lines -Encoding utf8
    return
}
$scriptFile = Join-Path ([System.IO.Path]::GetTempPath()) ("last-elevator-" + [guid]::NewGuid().ToString('N') + '.luau')
try {
    Set-Content -LiteralPath $scriptFile -Value $lines -Encoding utf8
    & $Luau $scriptFile
    $result = $LASTEXITCODE
} finally {
    if (Test-Path -LiteralPath $scriptFile) { Remove-Item -LiteralPath $scriptFile }
}
exit $result
