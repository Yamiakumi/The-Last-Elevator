param([string]$Luau, [string]$BundleOnlyPath)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
if (-not $Luau) { $Luau = 'luau' }
$parts = @(
    'local function createArtDirection(Color3)'
    (Get-Content -LiteralPath (Join-Path $project 'src/shared/ArtDirection.luau') -Raw -Encoding utf8)
    'end'
    'local function loadWorld(game, require, Instance, Vector2, Vector3, CFrame, UDim2, Enum, TweenInfo, Color3, typeof)'
    (Get-Content -LiteralPath (Join-Path $project 'src/server/World.luau') -Raw -Encoding utf8)
    'end'
    (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'World.smoke.luau') -Raw -Encoding utf8)
)
$encoding = [System.Text.UTF8Encoding]::new($false)
if ($BundleOnlyPath) {
    $bundle = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($BundleOnlyPath)
    [System.IO.File]::WriteAllLines($bundle, [string[]]$parts, $encoding)
    return
}
$scriptFile = Join-Path ([System.IO.Path]::GetTempPath()) ("last-elevator-world-" + [guid]::NewGuid().ToString('N') + '.luau')
try {
    [System.IO.File]::WriteAllLines($scriptFile, [string[]]$parts, $encoding)
    & $Luau $scriptFile
    $result = $LASTEXITCODE
} finally {
    if (Test-Path -LiteralPath $scriptFile) { Remove-Item -LiteralPath $scriptFile }
}
exit $result
