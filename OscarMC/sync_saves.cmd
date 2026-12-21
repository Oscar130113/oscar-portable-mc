@echo off
setlocal EnableExtensions EnableDelayedExpansion
title OscarSync

if not defined OSCAR_HOME set "OSCAR_HOME=%~dp0gamehome"
if not defined OSCAR_BK set "OSCAR_BK=%~dp0..\saves_backup"

set /a IDLE=0

:loop
call :mirror

tasklist 2>nul | find /i "horizon" >nul
if errorlevel 1 (
  set /a IDLE+=1
) else (
  set /a IDLE=0
)
if !IDLE! GEQ 3 goto :done

ping -n 31 127.0.0.1 >nul
goto :loop

:done
call :mirror
exit /b 0

:mirror
if not exist "%OSCAR_BK%\saves" mkdir "%OSCAR_BK%\saves" >nul 2>nul
if exist "%OSCAR_HOME%\saves" robocopy "%OSCAR_HOME%\saves" "%OSCAR_BK%\saves" /MIR /MT:4 /R:2 /W:1 /NJH /NJS /NFL /NDL /NP >nul
exit /b
