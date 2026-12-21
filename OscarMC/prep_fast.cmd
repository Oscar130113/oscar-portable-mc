@echo off
title 准备极速模式（解压到 U 盘）
echo.
echo  正在把游戏解压到 U 盘 OscarMC\fast\home ...
echo   - 首次约需 40 分钟（取决于 U 盘写入速度）
echo   - 中途关窗口/拔盘也没关系，再次运行会跳过已完成文件，从断点继续
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0OscarMC\extract_shard.ps1" -Zip "%~dp0OscarMC\payload.zip" -Root "%~dp0OscarMC\fast\home" -Log "%~dp0OscarMC\fast\prep.log"
echo.
echo  完成后即可使用 启动-faster.cmd 或仪表盘里的「极速启动」。
echo.
pause
exit /b 0
