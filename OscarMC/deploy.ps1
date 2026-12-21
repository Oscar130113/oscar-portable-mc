param(
    [Parameter(Mandatory=$true)][string]$Zip,
    [Parameter(Mandatory=$true)][string]$Work
)
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

function Show-Bar([string]$label, [double]$done, [double]$total, [string]$extra) {
    $pct = if ($total -gt 0) { $done / $total } else { 1 }
    if ($pct -gt 1) { $pct = 1 }
    if ($pct -lt 0) { $pct = 0 }
    $w = 26
    $fill = [int]($pct * $w)
    $bar = ('#' * $fill) + ('-' * ($w - $fill))
    Write-Host ("`r{0} [{1}] {2,5:N1}% {3}   " -f $label, $bar, ($pct * 100), $extra) -NoNewline
}

if (-not (Test-Path -LiteralPath $Zip)) { Write-Host "`n[错误] 找不到 payload.zip"; exit 2 }
$gameHome = Join-Path $Work 'home'
$marker = Join-Path $gameHome 'versions\nightly-2026-11-15-280c0ed\.installed'
if (Test-Path -LiteralPath $marker) { Write-Host '本地已有游戏文件，跳过复制与解压'; exit 0 }
Remove-Item -LiteralPath $marker -Force -ErrorAction SilentlyContinue
if (-not (Test-Path -LiteralPath $Work)) { New-Item -ItemType Directory -Force -Path $Work | Out-Null }
$localZip = Join-Path $Work '_payload.zip'
$sw = [System.Diagnostics.Stopwatch]::StartNew()

# ---------- 阶段 1：把游戏包复制到本地盘（字节级进度条） ----------
$src = Get-Item -LiteralPath $Zip
$total = $src.Length
$in = [System.IO.File]::OpenRead($Zip)
$out = [System.IO.File]::Create($localZip)
$buf = New-Object byte[] (4MB)
$done = 0L
while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) {
    $out.Write($buf, 0, $n)
    $done += $n
    Show-Bar '1/2 复制游戏包到本地' $done $total ("{0,6:N1}/{1:N1} MB" -f ($done / 1MB), ($total / 1MB))
}
$in.Close()
$out.Close()
$t1 = $sw.Elapsed.TotalSeconds
Write-Host ("`r1/2 复制游戏包到本地 [已完成] {0:N1} MB，用时 {1:N1} 秒                    " -f ($total / 1MB), $t1)

# ---------- 阶段 2：解压到本地盘（条目进度条） ----------
Add-Type -AssemblyName System.IO.Compression.FileSystem
$za = [System.IO.Compression.ZipFile]::OpenRead($localZip)
$entries = $za.Entries
$count = $entries.Count
$i = 0
$lastShown = 0
foreach ($e in $entries) {
    $rel = $e.FullName -replace '/', '\'
    if ($rel -match '(^|\\)\.\.(\\|$)') { continue }
    $dest = Join-Path $gameHome $rel
    if ($e.FullName.EndsWith('/') -or ($e.Length -eq 0 -and $e.Name -eq '')) {
        if (-not (Test-Path -LiteralPath $dest)) { New-Item -ItemType Directory -Force -Path $dest | Out-Null }
    } else {
        $dir = [System.IO.Path]::GetDirectoryName($dest)
        if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
        $srcStream = $e.Open()
        $dstStream = [System.IO.File]::Open($dest, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write)
        try { $srcStream.CopyTo($dstStream, 1MB) } finally { $dstStream.Close(); $srcStream.Close() }
    }
    $i++
    if ($i -eq 1 -or ($i - $lastShown) -ge 25 -or $i -ge $count) {
        $lastShown = $i
        Show-Bar '2/2 解压游戏文件' $i $count ("{0}/{1} 个文件" -f $i, $count)
    }
}
$za.Dispose()
Remove-Item -LiteralPath $localZip -Force -ErrorAction SilentlyContinue
[IO.File]::WriteAllText($marker, '')
Write-Host
$t2 = $sw.Elapsed.TotalSeconds
if (Test-Path -LiteralPath $marker) {
    Write-Host ("完成：游戏包已就绪。复制 {0:N1} 秒 + 解压 {1:N1} 秒 = 共 {2:N1} 秒" -f $t1, ($t2 - $t1), $t2)
    exit 0
} else {
    Write-Host '[错误] 解压不完整，未找到 .installed 标记'
    exit 3
}
