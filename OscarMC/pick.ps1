$ErrorActionPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [System.Text.Encoding]::Default
foreach ($d in 'D','E','F','G') {
    $dir = "${d}:\OscarMC"
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    if (-not (Test-Path -LiteralPath $dir)) { continue }
    $t = Join-Path $dir ('_wtry_' + $PID + '.tmp')
    try { [IO.File]::WriteAllText($t, 'x') } catch { continue }
    if (-not (Test-Path -LiteralPath $t)) { continue }
    try { [IO.File]::Delete($t) } catch { }
    Write-Output $dir
    exit 0
}
exit 1
