@echo off
setlocal
title Dragon Mom - Bedrock LAN Probe

echo.
echo ==========================================
echo   Dragon Mom - Minecraft Bedrock LAN Probe
echo ==========================================
echo.
echo This tool only sends a Bedrock status ping.
echo It will NOT log in, join the world, or change saves.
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

set /p MC_HOST=Enter your Android phone LAN IP address: 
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

echo.
echo Starting the LAN status probe...
echo Target: %MC_HOST%:%MC_PORT%
echo.
set "MC_HOST=%MC_HOST%"
set "MC_PORT=%MC_PORT%"
call npm run probe

:end
echo.
echo Probe finished. Press any key to close this window.
pause >nul
endlocal
