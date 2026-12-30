@echo off
setlocal
title Dragon Mom - Read-only Bedrock Join Probe

echo.
echo ==========================================
echo   Dragon Mom - Read-only Bedrock Join Test
echo ==========================================
echo.
echo This test signs in and joins as a read-only player.
echo It will NOT move, build, break blocks, chat, or run commands.
echo.

where node >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Node.js is not installed.
  echo Install Node.js 24 or newer, then run this file again.
  echo https://nodejs.org/
  goto :end
)

node -e "process.exit(Number(process.versions.node.split('.')[0]) >= 24 ? 0 : 1)"
if errorlevel 1 (
  echo [ERROR] Node.js 24 or newer is required.
  node -v
  echo Please update Node.js from https://nodejs.org/
  goto :end
)

set /p MC_HOST=Server LAN IP: 
if "%MC_HOST%"=="" (
  echo [ERROR] No IP address entered.
  goto :end
)

set /p MC_PORT=Bedrock UDP port [19132]: 
if "%MC_PORT%"=="" set MC_PORT=19132

if not exist "node_modules\bedrock-protocol" (
  echo.
  echo Installing project dependencies. This may take a little while...
  call npm install
  if errorlevel 1 (
    echo [ERROR] Dependency installation failed.
    goto :end
  )
)

set "MC_HOST=%MC_HOST%"
set "MC_PORT=%MC_PORT%"
echo.
echo Starting the read-only join probe...
echo Target: %MC_HOST%:%MC_PORT%
echo.
call npm run join-probe

:end
echo.
echo Probe finished. Press any key to close this window.
pause >nul
endlocal
