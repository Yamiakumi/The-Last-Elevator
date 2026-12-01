param([string]$Luau, [string]$BundleOnlyPath)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
if (-not $Luau) { $Luau = 'luau' }
$modulePaths = [ordered]@{
    ArtDirection = 'src/shared/ArtDirection.luau'
    Catalog = 'src/shared/Catalog.luau'
    Config = 'src/shared/Config.luau'
    Style = 'src/client/Style.luau'
    Client = 'src/client/Main.client.luau'
}
$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add('local factories = {')
foreach ($entry in $modulePaths.GetEnumerator()) {
    $lines.Add($entry.Key + ' = function(env)')
    $lines.Add('local game, script, require, task, Enum, Instance, TweenInfo, Vector2, Color3, ColorSequence, UDim, UDim2 = env.game, env.script, env.require, env.task, env.Enum, env.Instance, env.TweenInfo, env.Vector2, env.Color3, env.ColorSequence, env.UDim, env.UDim2')
    $lines.Add((Get-Content -LiteralPath (Join-Path $project $entry.Value) -Raw))
    $lines.Add('end,')
}
$lines.Add('}')
$lines.Add((Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Interface.smoke.luau') -Raw))
if ($BundleOnlyPath) {
    Set-Content -LiteralPath $BundleOnlyPath -Value $lines -Encoding utf8
    return
}
$scriptFile = Join-Path ([System.IO.Path]::GetTempPath()) ("last-elevator-interface-" + [guid]::NewGuid().ToString('N') + '.luau')
try {
    Set-Content -LiteralPath $scriptFile -Value $lines -Encoding utf8
    & $Luau $scriptFile
    $result = $LASTEXITCODE
} finally {
    if (Test-Path -LiteralPath $scriptFile) { Remove-Item -LiteralPath $scriptFile }
}
exit $result
