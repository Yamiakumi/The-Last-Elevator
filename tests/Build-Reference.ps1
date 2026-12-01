$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$output = Join-Path $project 'Lift-Supermarket-Trial.rbxlx'
& (Join-Path $project '.tools/rojo/rojo.exe') build (Join-Path $project 'default.project.json') --output $output
if ($LASTEXITCODE -ne 0) { throw 'Rojo build failed' }
# Patch only the generated trial's Studio configuration. Never change production source for a test.
[xml]$place = Get-Content -LiteralPath $output -Raw
$module = $place.SelectSingleNode("//Item[@class='ModuleScript'][Properties/string[@name='Name']='Config']")
$source = $module.SelectSingleNode("Properties/ProtectedString[@name='Source']")
if (-not $source) { $source = $module.SelectSingleNode("Properties/string[@name='Source']") }
if (-not $source) { throw 'Missing Config source' }
$source.InnerText = $source.InnerText.Replace('ReferenceFloor = ""', 'ReferenceFloor = "market"')
$place.Save($output)
Write-Output "Built Studio-only trial: $output"
