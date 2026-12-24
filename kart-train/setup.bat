@echo off
setlocal
cd /d "%~dp0"
chcp 65001 >nul
set "PYTHONUTF8=1"
rem Local fork manages .venv with uv by default; set KART_PYTHON_MANAGER=pip or pass --pip for the legacy fallback.
if /i "%KART_PYTHON_MANAGER%"=="pip" goto pip_setup
if /i "%~1"=="--pip" goto pip_setup
where uv >nul 2>&1
if errorlevel 1 goto no_uv
if /i "%~1"=="--check" goto uv_check
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0webclone\bootstrap.ps1" -SkipPython
if errorlevel 1 goto failed
if exist "%~dp0.tools\node\node.exe" set "PATH=%~dp0.tools\node;%PATH%"
uv run --no-project --python 3.11 webclone\setup_env.py %*
set "SETUP_EXIT=%ERRORLEVEL%"
pause
exit /b %SETUP_EXIT%

:uv_check
if exist "%~dp0.tools\node\node.exe" set "PATH=%~dp0.tools\node;%PATH%"
if exist "%~dp0.venv\Scripts\python.exe" (
  "%~dp0.venv\Scripts\python.exe" webclone\setup_env.py %*
) else (
  uv run --no-project --no-python-downloads --python ">=3.10" webclone\setup_env.py %*
)
set "SETUP_EXIT=%ERRORLEVEL%"
pause
exit /b %SETUP_EXIT%

:pip_setup
set "KART_PYTHON_MANAGER=pip"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0webclone\bootstrap.ps1"
if errorlevel 1 goto failed
set /p PY=<"%~dp0.cache\python-path.txt"
if exist "%~dp0.tools\node\node.exe" set "PATH=%~dp0.tools\node;%PATH%"
"%PY%" webclone\setup_env.py %*
set "SETUP_EXIT=%ERRORLEVEL%"
pause
exit /b %SETUP_EXIT%

:no_uv
echo.
echo [ERROR] uv was not found on PATH.
echo Install uv first:
echo   winget install --id=astral-sh.uv -e
echo   or: powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
echo   Docs: https://docs.astral.sh/uv/getting-started/installation/
echo To use the legacy pip/mirror fallback explicitly, set KART_PYTHON_MANAGER=pip or run setup.bat --pip.
pause
exit /b 1

:failed
echo.
echo Python or Node.js could not be installed: see the line above. Open this file again to retry.
pause
exit /b 1
