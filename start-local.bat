@echo off
REM ── DRXStore local dev server (Windows) ──────────────────────────────
REM Serves this folder at http://localhost:8000 using PHP's built-in server.
REM Stop the server with Ctrl+C.

setlocal
cd /d "%~dp0"

REM PHP installed via winget is added to PATH, but an already-open shell may be stale.
set "PATH=%PATH%;%LOCALAPPDATA%\Microsoft\WinGet\Packages\PHP.PHP.NTS.8.3_Microsoft.Winget.Source_8wekyb3d8bbwe"

REM Custom php.ini (openssl, curl, mbstring, ...) lives outside the web root.
set "PHPRC=D:\drxstore-local\php.ini"

where php >nul 2>nul
if errorlevel 1 (
  echo PHP was not found on PATH.
  echo Install it with:  winget install PHP.PHP.NTS.8.3
  echo Then close and reopen this window and try again.
  pause
  exit /b 1
)

REM Already running? Just open the app.
powershell -NoProfile -Command "if (Get-NetTCPConnection -LocalPort 8000 -State Listen -ErrorAction SilentlyContinue) { exit 0 } else { exit 1 }"
if not errorlevel 1 (
  echo DRXStore is already running - opening http://localhost:8000/
  start "" "http://localhost:8000/"
  exit /b 0
)

REM While setup is unfinished, clear the one-time setup token so the wizard
REM starts cleanly (otherwise a non-token visit is refused with 403).
if not exist "data\settings.json" if exist "data\.setup_token" del /q "data\.setup_token"

echo Starting DRXStore at http://localhost:8000 ...
echo Keep this window open while you use the app. Press Ctrl+C to stop.
start "" "http://localhost:8000/"
php -S localhost:8000 -t "%~dp0"

endlocal
