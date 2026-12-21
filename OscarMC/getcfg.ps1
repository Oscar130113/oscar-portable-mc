# 读取 OscarMC\config.ini，输出 KEY=VALUE 供批处理 for /f 使用
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$cfg = Join-Path $dir 'config.ini'
$keys = @('medium_jiyu','medium_restore','medium_sync','fast_restore','fast_sync')
$h = @{}
foreach ($k in $keys) { $h[$k] = '1' }
if (Test-Path -LiteralPath $cfg) {
    foreach ($line in [IO.File]::ReadAllLines($cfg, [Text.Encoding]::UTF8)) {
        if ($line -match '^\s*#') { continue }
        if ($line -match '^\s*([A-Za-z0-9_]+)\s*=\s*(.*?)\s*$') {
            $k = $Matches[1].ToLower()
            if ($keys -contains $k) {
                $v = $Matches[2].Trim()
                if ($v -match '^[01]$') { $h[$k] = $v }
            }
        }
    }
}
foreach ($k in $keys) { Write-Output ($k.ToUpper() + '=' + $h[$k]) }
