param([string]$SetCfg='')
# Oscar 便携 MC 控制台（仪表盘）
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$usb  = Split-Path -Parent $root
$cfgPath = Join-Path $root 'config.ini'
$keys = @('medium_jiyu','medium_restore','medium_sync','fast_restore','fast_sync')
$script:cfg = @{}
foreach ($k in $keys) { $script:cfg[$k] = '1' }

function Read-Cfg {
    if (Test-Path -LiteralPath $cfgPath) {
        foreach ($line in [IO.File]::ReadAllLines($cfgPath, [Text.Encoding]::UTF8)) {
            if ($line -match '^\s*#' -or $line -match '^\s*$') { continue }
            if ($line -match '^\s*([A-Za-z0-9_]+)\s*=\s*([01])\s*$') {
                $k = $Matches[1].ToLower()
                if ($keys -contains $k) { $script:cfg[$k] = $Matches[2] }
            }
        }
    }
}
function Save-Cfg {
    $lines = @('# Oscar 便携 MC 设置（仪表盘自动写入）')
    foreach ($k in $keys) { $lines += ($k + '=' + $script:cfg[$k]) }
    [IO.File]::WriteAllLines($cfgPath, $lines, (New-Object System.Text.UTF8Encoding($false)))
}

if ($SetCfg) {
    Read-Cfg
    foreach ($part in ($SetCfg -split ',')) {
        if ($part -match '^([a-z_]+)=([01])$') {
            if ($keys -contains $Matches[1]) { $script:cfg[$Matches[1]] = $Matches[2] }
        }
    }
    Save-Cfg
    exit 0
}

Read-Cfg

try { $uiFont = New-Object System.Drawing.Font('Microsoft YaHei UI', 9.5) }
catch { $uiFont = New-Object System.Drawing.Font('SimSun', 9.5) }

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Oscar 便携 MC 控制台'
$form.Font = $uiFont
$form.ClientSize = New-Object System.Drawing.Size(620, 530)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedSingle'
$form.MaximizeBox = $false
$form.BackColor = [System.Drawing.Color]::FromArgb(248, 249, 251)

$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text = 'Oscar 便携 MC 控制台'
$lblTitle.Font = New-Object System.Drawing.Font($uiFont.FontFamily, 14, [System.Drawing.FontStyle]::Bold)
$lblTitle.Location = New-Object System.Drawing.Point(18, 10)
$lblTitle.Size = New-Object System.Drawing.Size(430, 32)
$form.Controls.Add($lblTitle)

$btnClose = New-Object System.Windows.Forms.Button
$btnClose.Text = '关闭'
$btnClose.Location = New-Object System.Drawing.Point(496, 12)
$btnClose.Size = New-Object System.Drawing.Size(106, 30)
$form.Controls.Add($btnClose)

$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.Location = New-Object System.Drawing.Point(18, 46)
$lblStatus.Size = New-Object System.Drawing.Size(590, 20)
$lblStatus.Font = New-Object System.Drawing.Font($uiFont.FontFamily, 9)
$form.Controls.Add($lblStatus)

# ---------- 启动模式 ----------
$grpMode = New-Object System.Windows.Forms.GroupBox
$grpMode.Text = '启动模式'
$grpMode.Location = New-Object System.Drawing.Point(14, 72)
$grpMode.Size = New-Object System.Drawing.Size(592, 116)
$form.Controls.Add($grpMode)

$rbFast = New-Object System.Windows.Forms.RadioButton
$rbFast.Text = '极速启动 — 直接读 U 盘运行，不复制、不启动极域解控（最快）'
$rbFast.Location = New-Object System.Drawing.Point(14, 24)
$rbFast.Size = New-Object System.Drawing.Size(562, 24)
$grpMode.Controls.Add($rbFast)

$rbMed = New-Object System.Windows.Forms.RadioButton
$rbMed.Text = '中等启动 — 复制到本地盘运行（首次约 3 分钟，之后约 18 秒，可带极域解控）'
$rbMed.Location = New-Object System.Drawing.Point(14, 50)
$rbMed.Size = New-Object System.Drawing.Size(562, 24)
$grpMode.Controls.Add($rbMed)

$btnLaunch = New-Object System.Windows.Forms.Button
$btnLaunch.Text = '启动游戏'
$btnLaunch.Font = New-Object System.Drawing.Font($uiFont.FontFamily, 10, [System.Drawing.FontStyle]::Bold)
$btnLaunch.Location = New-Object System.Drawing.Point(14, 78)
$btnLaunch.Size = New-Object System.Drawing.Size(180, 30)
$btnLaunch.BackColor = [System.Drawing.Color]::FromArgb(225, 238, 255)
$grpMode.Controls.Add($btnLaunch)

$btnJiyu = New-Object System.Windows.Forms.Button
$btnJiyu.Text = '仅启动 极域解控'
$btnJiyu.Location = New-Object System.Drawing.Point(206, 78)
$btnJiyu.Size = New-Object System.Drawing.Size(170, 30)
$grpMode.Controls.Add($btnJiyu)

$lblModeHint = New-Object System.Windows.Forms.Label
$lblModeHint.Text = '先选模式，再点「启动游戏」'
$lblModeHint.ForeColor = [System.Drawing.Color]::DimGray
$lblModeHint.Font = New-Object System.Drawing.Font($uiFont.FontFamily, 8.5)
$lblModeHint.Location = New-Object System.Drawing.Point(388, 84)
$lblModeHint.Size = New-Object System.Drawing.Size(196, 20)
$grpMode.Controls.Add($lblModeHint)

# ---------- 中等模式选项 ----------
$grpMed = New-Object System.Windows.Forms.GroupBox
$grpMed.Text = '中等模式选项'
$grpMed.Location = New-Object System.Drawing.Point(14, 196)
$grpMed.Size = New-Object System.Drawing.Size(592, 102)
$form.Controls.Add($grpMed)

$cbJiyu = New-Object System.Windows.Forms.CheckBox
$cbJiyu.Text = '自动复制并启动 极域解控（关掉则只启动游戏）'
$cbJiyu.Location = New-Object System.Drawing.Point(14, 24)
$cbJiyu.Size = New-Object System.Drawing.Size(562, 22)
$grpMed.Controls.Add($cbJiyu)

$cbRestore = New-Object System.Windows.Forms.CheckBox
$cbRestore.Text = '启动前从 U 盘存档备份恢复到本地'
$cbRestore.Location = New-Object System.Drawing.Point(14, 49)
$cbRestore.Size = New-Object System.Drawing.Size(562, 22)
$grpMed.Controls.Add($cbRestore)

$cbSync = New-Object System.Windows.Forms.CheckBox
$cbSync.Text = '后台每 30 秒把本地存档备份回 U 盘'
$cbSync.Location = New-Object System.Drawing.Point(14, 74)
$cbSync.Size = New-Object System.Drawing.Size(562, 22)
$grpMed.Controls.Add($cbSync)

# ---------- 极速模式选项 ----------
$grpFast = New-Object System.Windows.Forms.GroupBox
$grpFast.Text = '极速模式选项'
$grpFast.Location = New-Object System.Drawing.Point(14, 306)
$grpFast.Size = New-Object System.Drawing.Size(592, 78)
$form.Controls.Add($grpFast)

$cbFRestore = New-Object System.Windows.Forms.CheckBox
$cbFRestore.Text = '启动前从 U 盘存档备份恢复（与中等模式共用存档）'
$cbFRestore.Location = New-Object System.Drawing.Point(14, 24)
$cbFRestore.Size = New-Object System.Drawing.Size(562, 22)
$grpFast.Controls.Add($cbFRestore)

$cbFSync = New-Object System.Windows.Forms.CheckBox
$cbFSync.Text = '后台每 30 秒把极速模式存档写回 U 盘备份'
$cbFSync.Location = New-Object System.Drawing.Point(14, 49)
$cbFSync.Size = New-Object System.Drawing.Size(562, 22)
$grpFast.Controls.Add($cbFSync)

# ---------- 工具 ----------
$grpTools = New-Object System.Windows.Forms.GroupBox
$grpTools.Text = '工具'
$grpTools.Location = New-Object System.Drawing.Point(14, 392)
$grpTools.Size = New-Object System.Drawing.Size(592, 82)
$form.Controls.Add($grpTools)

$btnOpenBk = New-Object System.Windows.Forms.Button
$btnOpenBk.Text = '打开存档备份'
$btnOpenBk.Location = New-Object System.Drawing.Point(12, 26)
$btnOpenBk.Size = New-Object System.Drawing.Size(140, 30)
$grpTools.Controls.Add($btnOpenBk)

$btnOpenFast = New-Object System.Windows.Forms.Button
$btnOpenFast.Text = '打开极速目录'
$btnOpenFast.Location = New-Object System.Drawing.Point(158, 26)
$btnOpenFast.Size = New-Object System.Drawing.Size(132, 30)
$grpTools.Controls.Add($btnOpenFast)

$btnClean = New-Object System.Windows.Forms.Button
$btnClean.Text = '清理本地缓存'
$btnClean.Location = New-Object System.Drawing.Point(296, 26)
$btnClean.Size = New-Object System.Drawing.Size(132, 30)
$grpTools.Controls.Add($btnClean)

$btnReprep = New-Object System.Windows.Forms.Button
$btnReprep.Text = '重新准备极速模式'
$btnReprep.Location = New-Object System.Drawing.Point(434, 26)
$btnReprep.Size = New-Object System.Drawing.Size(148, 30)
$grpTools.Controls.Add($btnReprep)

$lblTip = New-Object System.Windows.Forms.Label
$lblTip.Text = '改动即时保存到 U 盘 OscarMC\config.ini。「极速启动」直读 U 盘、不启动极域解控；「中等启动」是否带极域解控由上面勾选决定。'
$lblTip.ForeColor = [System.Drawing.Color]::DimGray
$lblTip.Font = New-Object System.Drawing.Font($uiFont.FontFamily, 8.5)
$lblTip.Location = New-Object System.Drawing.Point(16, 482)
$lblTip.Size = New-Object System.Drawing.Size(588, 36)
$form.Controls.Add($lblTip)

# ---------- 初始值 ----------
$cbJiyu.Checked = ($script:cfg['medium_jiyu'] -eq '1')
$cbRestore.Checked = ($script:cfg['medium_restore'] -eq '1')
$cbSync.Checked = ($script:cfg['medium_sync'] -eq '1')
$cbFRestore.Checked = ($script:cfg['fast_restore'] -eq '1')
$cbFSync.Checked = ($script:cfg['fast_sync'] -eq '1')

function Update-Status {
    $fastMarker = Join-Path $root 'fast\shard0.ok'
    $script:fastReady = Test-Path -LiteralPath $fastMarker
    $script:medPath = $null
    foreach ($d in 'D','E','F','G') {
        if (Test-Path -LiteralPath ($d + ':\OscarMC\home\versions\nightly-2026-11-15-280c0ed\.installed')) { $script:medPath = ($d + ':\OscarMC'); break }
    }
    $s = 'U 盘: ' + $usb + '   |   极速模式: ' + $(if ($script:fastReady) { '已就绪' } else { '未准备' }) + '   |   本地缓存: ' + $(if ($script:medPath) { '已安装 (' + $script:medPath + ')' } else { '未安装' })
    $lblStatus.Text = $s
    $lblStatus.ForeColor = if ($script:fastReady) { [System.Drawing.Color]::FromArgb(0, 120, 60) } else { [System.Drawing.Color]::FromArgb(170, 80, 0) }
}
Update-Status

if ($script:fastReady) { $rbFast.Checked = $true } else { $rbMed.Checked = $true }

# ---------- 事件 ----------
$cbJiyu.Add_CheckedChanged({ $script:cfg['medium_jiyu'] = if ($cbJiyu.Checked) { '1' } else { '0' }; Save-Cfg })
$cbRestore.Add_CheckedChanged({ $script:cfg['medium_restore'] = if ($cbRestore.Checked) { '1' } else { '0' }; Save-Cfg })
$cbSync.Add_CheckedChanged({ $script:cfg['medium_sync'] = if ($cbSync.Checked) { '1' } else { '0' }; Save-Cfg })
$cbFRestore.Add_CheckedChanged({ $script:cfg['fast_restore'] = if ($cbFRestore.Checked) { '1' } else { '0' }; Save-Cfg })
$cbFSync.Add_CheckedChanged({ $script:cfg['fast_sync'] = if ($cbFSync.Checked) { '1' } else { '0' }; Save-Cfg })

$btnLaunch.Add_Click({
    if ($rbFast.Checked) {
        if (-not (Test-Path -LiteralPath (Join-Path $root 'fast\shard0.ok'))) {
            [System.Windows.Forms.MessageBox]::Show("极速模式尚未准备。`n`n请先点「重新准备极速模式」（首次约 40 分钟，一次性），或改选「中等启动」。", '极速模式未就绪', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information) | Out-Null
            return
        }
        Start-Process -FilePath (Join-Path $usb '启动-faster.cmd') -WorkingDirectory $usb
    } else {
        Start-Process -FilePath (Join-Path $usb '启动-中等.cmd') -WorkingDirectory $usb
    }
    $form.Close()
})

$exeName = '极域解控（jiyutainer).exe'
$btnJiyu.Add_Click({
    $src = Join-Path $root $exeName
    if (-not (Test-Path -LiteralPath $src)) {
        [System.Windows.Forms.MessageBox]::Show('找不到 ' + $exeName, '极域解控', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning) | Out-Null
        return
    }
    $started = $false
    try {
        $dstDir = 'D:\A'
        if (-not (Test-Path -LiteralPath $dstDir)) { New-Item -ItemType Directory -Force -Path $dstDir | Out-Null }
        $dst = Join-Path $dstDir $exeName
        Copy-Item -LiteralPath $src -Destination $dst -Force
        Start-Process -FilePath $dst
        $started = $true
    } catch { $started = $false }
    if (-not $started) {
        try { Start-Process -FilePath $src } catch {
            [System.Windows.Forms.MessageBox]::Show('启动失败：' + $_.Exception.Message, '极域解控', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
        }
    }
})

$btnOpenBk.Add_Click({
    $p = Join-Path $usb 'saves_backup\saves'
    if (-not (Test-Path -LiteralPath $p)) { New-Item -ItemType Directory -Force -Path $p | Out-Null }
    Start-Process -FilePath 'explorer.exe' -ArgumentList $p
})

$btnOpenFast.Add_Click({
    $p = Join-Path $root 'fast'
    if (-not (Test-Path -LiteralPath $p)) { New-Item -ItemType Directory -Force -Path $p | Out-Null }
    Start-Process -FilePath 'explorer.exe' -ArgumentList $p
})

$btnClean.Add_Click({
    $r = [System.Windows.Forms.MessageBox]::Show("确定清理本地缓存（D:\OscarMC 等已复制的游戏文件）吗？`n`n只会删除本地副本，U 盘里的游戏包和存档不受影响。下次「中等启动」会重新复制解压（约 3 分钟）。", '清理本地缓存', [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Question)
    if ($r -ne [System.Windows.Forms.DialogResult]::Yes) { return }
    Get-Process -Name 'horizon-client','horizon-launcher' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 800
    foreach ($d in 'D','E','F','G') {
        $p = $d + ':\OscarMC'
        if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Recurse -Force -ErrorAction SilentlyContinue }
    }
    Update-Status
    [System.Windows.Forms.MessageBox]::Show('已清理本地缓存。', '清理本地缓存', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information) | Out-Null
})

$btnReprep.Add_Click({
    if (Test-Path -LiteralPath (Join-Path $root 'fast\shard0.ok')) {
        $r = [System.Windows.Forms.MessageBox]::Show("极速模式已经就绪。`n`n重新准备会检查并补齐缺失文件（已存在的会跳过，通常很快）。继续吗？", '重新准备极速模式', [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Question)
        if ($r -ne [System.Windows.Forms.DialogResult]::Yes) { return }
    }
    $p = Join-Path $root 'prep_fast.cmd'
    if (-not (Test-Path -LiteralPath $p)) {
        [System.Windows.Forms.MessageBox]::Show('找不到 prep_fast.cmd', '错误', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
        return
    }
    Start-Process -FilePath $p
})

$btnClose.Add_Click({ $form.Close() })

[void]$form.ShowDialog()
