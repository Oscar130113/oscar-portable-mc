@echo off
setlocal EnableExtensions
title Oscar 中等启动 (复制到本地盘)

set "USB=%~dp0"
if "%USB:~-1%"=="\" set "USB=%USB:~0,-1%"
set "PAYLOAD=%USB%\OscarMC"
set "BK=%USB%\saves_backup"
set "JY_NAME=极域解控（jiyutainer).exe"

set "MEDIUM_JIYU=1"
set "MEDIUM_RESTORE=1"
set "MEDIUM_SYNC=1"
for /f "delims=" %%L in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%PAYLOAD%\getcfg.ps1" 2^>nul') do set "%%L"

set "WORK="
for /f "delims=" %%W in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%PAYLOAD%\pick.ps1" 2^>nul') do set "WORK=%%W"
if not defined WORK (
  echo.
  echo [X] 没有找到可写的本地盘（D/E/F/G），无法运行。
  echo.
  pause
  exit /b 1
)
set "HORIZON_LAUNCHER_HOME=%WORK%\home"
set "HORIZON_HOME=%WORK%\gamehome"
set "ADIR=%WORK:~0,2%\A"

echo.
echo  ============================================
echo   Oscar 便携 MC  -  中等模式（复制到本地盘）
echo   本地工作目录: %WORK%
echo   极域解控目录: %ADIR%
echo   设置: 极域解控=%MEDIUM_JIYU%  恢复存档=%MEDIUM_RESTORE%  自动备份=%MEDIUM_SYNC%
echo  ============================================
echo.

echo [1/5] 检查本地游戏文件...
if exist "%HORIZON_LAUNCHER_HOME%\versions\nightly-2026-11-15-280c0ed\.installed" goto :havefiles
echo       首次运行：正在把游戏复制到本地并解压（带进度条，约 1-2 分钟）...
powershell -NoProfile -ExecutionPolicy Bypass -File "%PAYLOAD%\deploy.ps1" -Zip "%PAYLOAD%\payload.zip" -Work "%WORK%"
if not exist "%HORIZON_LAUNCHER_HOME%\versions\nightly-2026-11-15-280c0ed\.installed" (
  echo [X] 复制或解压失败，请确认本地盘空间足够。
  pause
  exit /b 1
)
goto :launcher
:havefiles
echo       本地已有游戏文件，跳过复制解压

:launcher
echo [2/5] 复制启动器...
powershell -NoProfile -Command "Copy-Item -LiteralPath '%PAYLOAD%\horizon-launcher.exe' -Destination '%WORK%\horizon-launcher.exe' -Force"
powershell -NoProfile -Command "$h='%HORIZON_HOME%'; $s='%PAYLOAD%\seed'; if(-not (Test-Path -LiteralPath $h)){New-Item -ItemType Directory -Force -Path $h|Out-Null}; foreach($n in 'options.txt','horizon-graphics.txt'){ if(-not (Test-Path -LiteralPath ($h+'\'+$n)) -and (Test-Path -LiteralPath ($s+'\'+$n))){ Copy-Item -LiteralPath ($s+'\'+$n) -Destination ($h+'\'+$n) -Force } }"

echo [3/5] 从 U 盘恢复存档...
if "%MEDIUM_RESTORE%"=="0" goto :no_restore
if exist "%BK%\saves" (
  powershell -NoProfile -Command "$d='%HORIZON_HOME%\saves'; $src='%BK%\saves'; if(-not (Test-Path -LiteralPath $d)){New-Item -ItemType Directory -Force -Path $d|Out-Null}; Copy-Item -Path ($src+'\*') -Destination $d -Recurse -Force"
  echo       已恢复
) else (
  echo       U 盘暂无存档，跳过
)
goto :restore_done
:no_restore
echo       已按仪表盘设置跳过（保留本地存档）
:restore_done

echo [4/5] 启动后台存档同步（每 30 秒备份到 U 盘）...
if "%MEDIUM_SYNC%"=="0" goto :no_sync
set "OSCAR_HOME=%HORIZON_HOME%"
set "OSCAR_BK=%BK%"
start "OscarSync" /min cmd /c ""%PAYLOAD%\sync_saves.cmd""
goto :sync_done
:no_sync
echo       已按仪表盘设置跳过（不自动备份）
:sync_done

echo [5/5] 复制并运行 极域解控...
if "%MEDIUM_JIYU%"=="0" goto :no_jy
if not exist "%PAYLOAD%\%JY_NAME%" goto :no_jy
powershell -NoProfile -Command "[void][IO.Directory]::CreateDirectory('%ADIR%')"
powershell -NoProfile -Command "Copy-Item -LiteralPath '%PAYLOAD%\%JY_NAME%' -Destination '%ADIR%\%JY_NAME%' -Force"
echo       已复制到 %ADIR%\%JY_NAME%
start "" "%ADIR%\%JY_NAME%"
ping -n 2 127.0.0.1 >nul
echo       已启动 极域解控
goto :jy_done
:no_jy
echo       已按仪表盘设置跳过 极域解控
:jy_done

echo [启动] 正在启动 Horizon ...
start "" "%WORK%\horizon-launcher.exe" play

echo.
echo  已启动，可以关闭本窗口。
echo  存档位置: %HORIZON_HOME%\saves
echo  每 30 秒自动备份到 U 盘: %BK%\saves
echo.
ping -n 4 127.0.0.1 >nul
exit /b 0
