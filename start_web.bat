@echo off
setlocal enabledelayedexpansion

REM ===========================================================================
REM Antigravity Web Launcher for Windows (Zero-Electron Overhead)
REM Starts Antigravity in browser-based Web mode, saving RAM.
REM ===========================================================================

set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%"

if not exist "%~dp0.venv\Scripts\python.exe" (
    echo [agy-proxy] No local .venv found, bootstrapping...
    call :bootstrap_venv
    if errorlevel 1 goto :no_python
)

"%~dp0.venv\Scripts\python.exe" -c "import uvicorn" >nul 2>nul
if errorlevel 1 (
    echo [agy-proxy] Dependencies incomplete, installing...
    call :install_deps
    if errorlevel 1 goto :install_failed
)

echo [agy-proxy] Starting Web Mode via local .venv...
"%~dp0.venv\Scripts\python.exe" -m agy_proxy.cli web %*
goto :eof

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
echo [agy-proxy] Dependency installation failed. Check the output above.
pause
exit /b 1

:no_python
echo [agy-proxy] Python 3.10+ is required to run Antigravity Web Mode.
pause
exit /b 1
