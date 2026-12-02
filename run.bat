@echo off
setlocal EnableExtensions EnableDelayedExpansion

REM ============================================================
REM Maritime Logistics Big Data Platform - Auto Start / Stop
REM Compatible with Windows 11 CMD and PowerShell (.\run.bat)
REM Usage:
REM   run.bat         -> Interactive Menu
REM   run.bat start   -> Start server & open browser
REM   run.bat stop    -> Stop server & release port
REM ============================================================

set "PORT=3000"
set "APP_DIR=%~dp0"
if "%APP_DIR:~-1%"=="\" set "APP_DIR=%APP_DIR:~0,-1%"
set "PID_FILE=%APP_DIR%\.server.pid"

if /I "%~1"=="start" goto :START_SERVER
if /I "%~1"=="stop" goto :STOP_SERVER

:MENU
cls
echo ============================================================
echo   Maritime Logistics AI Dashboard - Server Control (:%PORT%)
echo ============================================================
echo   [1] Start Server and Open Demo Dashboard (index.htm)
echo   [2] Start Server and Open Exercise Dashboard (index2.html)
echo   [3] Stop Web Server
echo   [4] Exit
echo ============================================================
set /p "CHOICE=Select option (1-4): "
if "%CHOICE%"=="1" set "TARGET_PAGE=index.htm" & goto :START_SERVER
if "%CHOICE%"=="2" set "TARGET_PAGE=index2.html" & goto :START_SERVER
if "%CHOICE%"=="3" goto :STOP_SERVER
if "%CHOICE%"=="4" exit /b 0
goto :MENU

:START_SERVER
if "%TARGET_PAGE%"=="" set "TARGET_PAGE=index.htm"
call :STOP_SILENT

where node >nul 2>nul
if %ERRORLEVEL%==0 (
    echo [START] Node.js detected. Launching server.js on port %PORT%...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$p = Start-Process -FilePath 'node' -ArgumentList '\"%APP_DIR%\server.js\"' -WorkingDirectory '%APP_DIR%' -WindowStyle Hidden -PassThru; Set-Content -Path '%PID_FILE%' -Value $p.Id"
) else (
    echo [START] Node.js not in PATH. Launching PowerShell server.ps1 on port %PORT%...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$p = Start-Process -FilePath 'powershell' -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden','-File','\"%APP_DIR%\server.ps1\"','-Port','%PORT%','-Root','\"%APP_DIR%\"' -PassThru; Set-Content -Path '%PID_FILE%' -Value $p.Id"
)

ping -n 3 127.0.0.1 >nul
echo [OK] Server running at http://127.0.0.1:%PORT%/%TARGET_PAGE%
start "" "http://127.0.0.1:%PORT%/%TARGET_PAGE%"
if "%~1"=="" pause
exit /b 0

:STOP_SERVER
call :STOP_SILENT
echo [STOP] Web server stopped and Port %PORT% released.
if "%~1"=="" pause
exit /b 0

:STOP_SILENT
if exist "%PID_FILE%" (
    set /p SERVER_PID=<"%PID_FILE%"
    if not "!SERVER_PID!"=="" (
        taskkill /PID !SERVER_PID! /T /F >nul 2>nul
    )
    del /f /q "%PID_FILE%" >nul 2>nul
)
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":%PORT% " ^| findstr "LISTENING"') do (
    taskkill /PID %%a /T /F >nul 2>nul
)
exit /b 0
