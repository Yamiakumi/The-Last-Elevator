param([string]$Luau, [string]$BundleOnlyPath)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
if (-not $Luau) { $Luau = Join-Path $project '.tools/luau/luau.exe' }
$moduleNames = 'FloorScenery', 'MarketRules', 'MarketMission', 'FloorMarket', 'FloorDiner', 'FloorCastle', 'FloorArcade', 'FloorMoon', 'FloorEndings', 'Floors'
$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add('local factories = {')
foreach ($moduleName in $moduleNames) {
    $lines.Add($moduleName + ' = function(environment)')
    $lines.Add('local game, script, require, Enum, Instance, Color3, CFrame, Vector3, UDim, UDim2, TweenInfo, os = environment.game, environment.script, environment.require, environment.Enum, environment.Instance, environment.Color3, environment.CFrame, environment.Vector3, environment.UDim, environment.UDim2, environment.TweenInfo, environment.os')
    $lines.Add((Get-Content -LiteralPath (Join-Path $project ('src/server/' + $moduleName + '.luau')) -Raw -Encoding utf8))
    $lines.Add('end,')
}
$lines.Add('}')
$lines.Add((Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Floors.smoke.luau') -Raw -Encoding utf8))
if ($BundleOnlyPath) {
    $bundleFile = if ([System.IO.Path]::IsPathRooted($BundleOnlyPath)) { $BundleOnlyPath } else { Join-Path (Get-Location) $BundleOnlyPath }
    [System.IO.File]::WriteAllLines($bundleFile, $lines, [System.Text.UTF8Encoding]::new($false))
    return
}
$scriptFile = Join-Path ([System.IO.Path]::GetTempPath()) ('last-elevator-floors-' + [guid]::NewGuid().ToString('N') + '.luau')
try {
    [System.IO.File]::WriteAllLines($scriptFile, $lines, [System.Text.UTF8Encoding]::new($false))
    & $Luau $scriptFile
    $result = $LASTEXITCODE
} finally {
    if (Test-Path -LiteralPath $scriptFile) { Remove-Item -LiteralPath $scriptFile }
}
exit $result
