$ErrorActionPreference = 'Stop'
$sevenZip = 'C:\Program Files\7-Zip\7z.exe'
$archive = 'e:\GPT-SoVITS\.deploy-logs\downloads\GPT-SoVITS-v2pro-20250604-nvidia50.7z'
$work = 'e:\GPT-SoVITS\.deploy-logs\pkg-extract'
$target = 'e:\GPT-SoVITS\runtime'

Write-Output 'Extracting runtime from integrated package...'
Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $work | Out-Null
& $sevenZip x $archive 'GPT-SoVITS-v2pro-20250604-nvidia50/runtime/*' "-o$work" -y -bso0 -bsp0
if ($LASTEXITCODE -ne 0) { throw "Runtime extraction failed with $LASTEXITCODE" }

$src = Join-Path $work 'GPT-SoVITS-v2pro-20250604-nvidia50\runtime'
if (-not (Test-Path $src)) { throw "Extracted runtime not found at $src" }
if (Test-Path $target) { Remove-Item $target -Recurse -Force }
Move-Item -Path $src -Destination $target
Write-Output 'DONE'
