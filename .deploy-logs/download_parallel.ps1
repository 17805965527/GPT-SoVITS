param(
    [Parameter(Mandatory = $true)][string]$Url,
    [Parameter(Mandatory = $true)][string]$Out,
    [int]$Parts = 8
)
$ErrorActionPreference = 'Stop'
$logDir = Split-Path $Out -Parent
New-Item -ItemType Directory -Force -Path $logDir | Out-Null

$headers = curl.exe -sIL --max-time 60 $Url
$lenLine = $headers | Select-String '^content-length:' | Select-Object -Last 1
if (-not $lenLine) { throw "Cannot determine content length for $Url" }
$len = [long]($lenLine.ToString().Split(':')[1].Trim())
$chunk = [math]::Ceiling($len / $Parts)
$leaf = Split-Path $Out -Leaf
$jobs = @()

for ($i = 0; $i -lt $Parts; $i++) {
    $start = $i * $chunk
    $end = [math]::Min($len - 1, ($i + 1) * $chunk - 1)
    if ($start -gt $end) { continue }
    $part = "$Out.part$i"
    $curlArgs = @('-L', '--fail', '--retry', '6', '--retry-delay', '3', '-sS', '-r', "$start-$end", '-o', $part, $Url)
    $p = Start-Process -FilePath 'curl.exe' -ArgumentList $curlArgs -RedirectStandardError "$logDir/$leaf.part$i.err" -RedirectStandardOutput "$logDir/$leaf.part$i.out" -PassThru -WindowStyle Hidden
    $jobs += [pscustomobject]@{ Process = $p; Start = $start; End = $end; Part = $part }
    Write-Output "START part $i bytes $start-$end"
}

foreach ($j in $jobs) { $j.Process.WaitForExit() }
foreach ($j in $jobs) {
    $expected = $j.End - $j.Start + 1
    $actual = (Get-Item $j.Part).Length
    if ($actual -ne $expected) { throw "Part size mismatch: $($j.Part) $actual != $expected" }
}

$partList = ($jobs | ForEach-Object { "`"$($_.Part)`"" }) -join ' '
& cmd.exe /c "copy /b $partList `"$Out`" >nul"
if ((Get-Item $Out).Length -ne $len) { throw "Merged file size mismatch: $Out" }
foreach ($j in $jobs) { Remove-Item $j.Part -Force }
Write-Output "DONE $Out $len bytes"
