@echo off
setlocal
title Antigravity Proxy Server

set "AGY_CALLER_CWD=%CD%"
cd /d "%~dp0"

if not exist "%~dp0.venv\Scripts\python.exe" (
    echo [Antigravity Proxy] No local .venv found, bootstrapping...
    call :bootstrap_venv
    if errorlevel 1 goto :no_python
)

"%~dp0.venv\Scripts\python.exe" -c "import uvicorn" >nul 2>nul
if errorlevel 1 (
    echo [Antigravity Proxy] Dependencies incomplete, installing...
    call :install_deps
    if errorlevel 1 goto :install_failed
)

"%~dp0.venv\Scripts\python.exe" "%~dp0scripts\port_guard.py" %*
if errorlevel 11 goto :already_running
if errorlevel 10 goto :port_busy

echo [Antigravity Proxy] Starting via local .venv...
"%~dp0.venv\Scripts\python.exe" main.py %*
set "AGY_EXIT=%ERRORLEVEL%"
if not "%AGY_EXIT%"=="0" (
    echo.
    echo [ERROR] Antigravity Proxy exited with code %AGY_EXIT%.
    echo [ERROR] Read the error above, then fix and run this file again.
    pause
)
if "%~1"=="" pause
goto :eof

:already_running
echo [Antigravity Proxy] Reusing the running instance. No second server started.
pause
exit /b 0

:port_busy
echo [Antigravity Proxy] Startup aborted to avoid a port collision.
pause
exit /b 1

:bootstrap_venv
where py >nul 2>nul
if not errorlevel 1 (
    py -m venv "%~dp0.venv"
    goto :bootstrap_check
)
where python >nul 2>nul
if not errorlevel 1 (
    python -m venv "%~dp0.venv"
    goto :bootstrap_check
)
exit /b 1

:bootstrap_check
if not exist "%~dp0.venv\Scripts\python.exe" exit /b 1
"%~dp0.venv\Scripts\python.exe" -m pip install --upgrade pip >nul 2>nul
call :install_deps
exit /b %ERRORLEVEL%

:install_deps
"%~dp0.venv\Scripts\python.exe" -m pip install -r "%~dp0requirements.txt"
if errorlevel 1 exit /b 1
"%~dp0.venv\Scripts\python.exe" -m pip install -e "%~dp0."
exit /b %ERRORLEVEL%

:install_failed
echo [ERROR] Dependency installation failed. Check the output above.
pause
exit /b 1

:no_python
echo [ERROR] Neither 'py' nor 'python' was found in your PATH.
echo Please install Python 3.10+ from https://www.python.org
pause
exit /b 1
