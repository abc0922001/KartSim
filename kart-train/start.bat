@echo off
setlocal
cd /d "%~dp0"
chcp 65001 >nul
set "PYTHONUTF8=1"
if exist "%~dp0.cache\setup-ok" if exist "%~dp0.venv\Scripts\python.exe" goto run
echo ============================================
echo  First run: preparing Python, Node.js and game resources.
echo  Setup can resume if interrupted. Run start.bat again to continue.
echo ============================================
if /i "%KART_PYTHON_MANAGER%"=="pip" goto pip_setup
where uv >nul 2>&1
if errorlevel 1 goto no_uv
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0webclone\bootstrap.ps1" -SkipPython
if errorlevel 1 goto failed
if exist "%~dp0.tools\node\node.exe" set "PATH=%~dp0.tools\node;%PATH%"
uv run --no-project --python 3.11 webclone\setup_env.py
if errorlevel 1 goto failed
goto run

:pip_setup
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0webclone\bootstrap.ps1"
if errorlevel 1 goto failed
set /p SETUP_PY=<"%~dp0.cache\python-path.txt"
if exist "%~dp0.tools\node\node.exe" set "PATH=%~dp0.tools\node;%PATH%"
"%SETUP_PY%" webclone\setup_env.py --pip
if errorlevel 1 goto failed

:run
set "PY=%~dp0.venv\Scripts\python.exe"
if exist "%~dp0.tools\node\node.exe" set "PATH=%~dp0.tools\node;%PATH%"
cd /d "%~dp0"
echo ============================================
echo  KartSim Panel  http://127.0.0.1:8890/
echo  Training, replays and map sections open from this panel.
echo  Keep this window open while using the panel.
echo  Closing it also stops all background services and child processes.
echo ============================================
"%PY%" webclone\rl\panel.py --start-services %*
if errorlevel 1 pause
exit /b

:no_uv
echo.
echo [ERROR] uv was not found on PATH.
echo Install uv first:
echo   winget install --id=astral-sh.uv -e
echo   or: powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
echo   Docs: https://docs.astral.sh/uv/getting-started/installation/
echo To use the legacy pip/mirror fallback explicitly, set KART_PYTHON_MANAGER=pip.
pause
exit /b 1

:failed
echo.
echo Setup failed. Check the messages above, then run start.bat again.
pause
exit /b 1
