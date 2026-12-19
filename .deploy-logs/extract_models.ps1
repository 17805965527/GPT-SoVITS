$ErrorActionPreference = 'Stop'
$sevenZip = 'C:\Program Files\7-Zip\7z.exe'
$root = 'e:\GPT-SoVITS'
$dl = "$root\.deploy-logs\downloads"

Write-Output 'Extracting pretrained models...'
& $sevenZip x "$dl\pretrained_models.zip" -o"$root\GPT_SoVITS" -y -bso0 -bsp0
if ($LASTEXITCODE -ne 0) { throw "pretrained_models.zip extraction failed with $LASTEXITCODE" }

Write-Output 'Extracting G2PWModel...'
& $sevenZip x "$dl\G2PWModel.zip" -o"$root\GPT_SoVITS\text" -y -bso0 -bsp0
if ($LASTEXITCODE -ne 0) { throw "G2PWModel.zip extraction failed with $LASTEXITCODE" }

Write-Output 'Extracting UVR5 weights...'
& $sevenZip x "$dl\uvr5_weights.zip" -o"$root\tools\uvr5" -y -bso0 -bsp0
if ($LASTEXITCODE -ne 0) { throw "uvr5_weights.zip extraction failed with $LASTEXITCODE" }

Write-Output 'DONE'
