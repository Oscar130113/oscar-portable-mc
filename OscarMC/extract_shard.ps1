param([string]$Zip,[string]$Root,[int]$Shard=0,[int]$Shards=1,[int]$Limit=0,[string]$Log='')
$ErrorActionPreference='SilentlyContinue'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$z=[IO.Compression.ZipFile]::OpenRead($Zip)
$i=-1; $done=0
$marker = Join-Path $Root 'versions\nightly-2026-11-15-280c0ed\.installed'
$okFile = Join-Path (Split-Path $Root -Parent) ("shard$Shard.ok")
if($Limit -eq 0){
  Remove-Item -LiteralPath $okFile -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $marker -Force -ErrorAction SilentlyContinue
}
$total = 0
foreach($e in $z.Entries){ if(-not $e.FullName.EndsWith('/')){ $total++ } }
$sw=[Diagnostics.Stopwatch]::StartNew()
if($Log){ "start $(Get-Date -Format HH:mm:ss) totalfiles=$total" | Out-File $Log -Append -Encoding utf8 }
Write-Host ("开始解压：共 {0} 个文件（已存在的会跳过）..." -f $total)
foreach($e in $z.Entries){
  if($e.FullName.EndsWith('/')){continue}
  $i++
  if(($i % $Shards) -ne $Shard){continue}
  if($Limit -gt 0 -and $done -ge $Limit){break}
  $rel=$e.FullName -replace '/','\'
  if($rel -match '(^|\\)\.\.(\\|$)'){continue}
  $d=Join-Path $Root $rel
  $skip=$false
  if(Test-Path -LiteralPath $d){ try{ if((Get-Item -LiteralPath $d).Length -eq $e.Length){ $skip=$true } }catch{} }
  if(-not $skip){
    $dir=[IO.Path]::GetDirectoryName($d)
    if(-not (Test-Path -LiteralPath $dir)){ New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    $s=$e.Open(); $t=[IO.File]::Open($d,'Create','Write')
    try{ $s.CopyTo($t,1MB) } finally { $t.Close(); $s.Close() }
  }
  $done++
  if(($done % 200) -eq 0){
    $fps = [math]::Round($done / [math]::Max(0.1,$sw.Elapsed.TotalSeconds), 1)
    $left = [math]::Round(($total - $done) / [math]::Max(1,$fps) / 60, 1)
    $msg = "$(Get-Date -Format HH:mm:ss) processed=$done/$total fps=$fps left~${left}min"
    if($Log){ $msg | Out-File $Log -Append -Encoding utf8 }
    Write-Host ("[{0}] 进度 {1}/{2}  （{3} 文件/秒，剩余约 {4} 分钟）" -f (Get-Date -Format HH:mm:ss), $done, $total, $fps, $left)
  }
}
$z.Dispose()
if($Limit -eq 0){
  [IO.File]::WriteAllText($marker, '')
  'ALLDONE' | Out-File -FilePath $okFile -Encoding ascii
  $msg="end $(Get-Date -Format HH:mm:ss) done=$done"
  if($Log){ $msg | Out-File $Log -Append -Encoding utf8 }
  Write-Host ("解压完成：共处理 {0} 个文件，用时 {1} 分钟" -f $done, [math]::Round($sw.Elapsed.TotalMinutes,1))
}
