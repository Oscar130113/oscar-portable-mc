@echo off
setlocal EnableExtensions
title Oscar 极速启动 (直读 U 盘)

set "USB=%~dp0"
if "%USB:~-1%"=="\" set "USB=%USB:~0,-1%"
set "PAYLOAD=%USB%\OscarMC"
set "FROOT=%PAYLOAD%\fast"
set "FHOME=%FROOT%\home"
set "FGAME=%FROOT%\gamehome"
set "BK=%USB%\saves_backup"
set "HORIZON_LAUNCHER_HOME=%FHOME%"
set "HORIZON_HOME=%FGAME%"

if not exist "%FROOT%\shard0.ok" goto :noprep

set "FAST_RESTORE=1"
set "FAST_SYNC=1"
if exist "%PAYLOAD%\config.ini" for /f "usebackq tokens=1,2 delims== " %%A in ("%PAYLOAD%\config.ini") do if /i "%%A"=="fast_restore" set "FAST_RESTORE=%%B"
if exist "%PAYLOAD%\config.ini" for /f "usebackq tokens=1,2 delims== " %%A in ("%PAYLOAD%\config.ini") do if /i "%%A"=="fast_sync" set "FAST_SYNC=%%B"

echo.
echo  ============================================
echo   Oscar 便携 MC  -  极速模式（直读 U 盘）
echo   U 盘目录: %FROOT%
echo   设置: 恢复存档=%FAST_RESTORE%  自动写回备份=%FAST_SYNC%
echo  ============================================
echo.

echo [1/4] 检查极速模式文件... 已就绪（不复制、不解压）
if not exist "%FGAME%" mkdir "%FGAME%"
if not exist "%FGAME%\options.txt" if exist "%PAYLOAD%\seed\options.txt" copy /y "%PAYLOAD%\seed\options.txt" "%FGAME%\options.txt" >nul
if not exist "%FGAME%\horizon-graphics.txt" if exist "%PAYLOAD%\seed\horizon-graphics.txt" copy /y "%PAYLOAD%\seed\horizon-graphics.txt" "%FGAME%\horizon-graphics.txt" >nul

echo [2/4] 存档处理...
if "%FAST_RESTORE%"=="0" goto :no_rest
if exist "%BK%\saves" robocopy "%BK%\saves" "%FGAME%\saves" /E /XO /R:1 /W:1 /NJH /NJS /NFL /NDL /NP >nul
echo       已从 U 盘备份同步最新存档
goto :rest_done
:no_rest
echo       已按仪表盘设置跳过恢复
:rest_done

echo [3/4] 启动后台存档回写（每 30 秒把极速存档写回 U 盘备份）...
if "%FAST_SYNC%"=="0" goto :no_sync
set "OSCAR_HOME=%FGAME%"
set "OSCAR_BK=%BK%"
start "OscarSync" /min cmd /c ""%PAYLOAD%\sync_saves.cmd""
goto :sync_done
:no_sync
echo       已按仪表盘设置跳过
:sync_done

echo [4/4] 正在直接启动 Horizon 客户端 ...
set "RD="
for /d %%R in ("%FHOME%\run\*") do set "RD=%%R"
if not defined RD goto :fallback
if not exist "%RD%\game\horizon-client.exe" goto :fallback
pushd "%RD%\game"
start "" "%RD%\game\horizon-client.exe" --resources "%FHOME%\versions\nightly-2026-11-15-280c0ed\.local\horizon-client\26.3"
popd
goto :started

:fallback
echo       首次需由启动器准备运行目录（约 3 分钟），之后即可秒开...
start "" "%PAYLOAD%\horizon-launcher.exe" play
goto :started

:started
echo.
echo  已启动，可以关闭本窗口。
echo  存档位置: %FGAME%\saves
echo.
ping -n 3 127.0.0.1 >nul
exit /b 0

:noprep
echo.
echo [X] 极速模式还没准备好（U 盘里还没有解压好的游戏文件）。
echo     准备方法：运行 启动-仪表盘.cmd，点「重新准备极速模式」（约 30-45 分钟，一次性）。
echo     或者改用 启动-中等.cmd（首次复制解压约 3 分钟）。
echo.
pause
exit /b 1
