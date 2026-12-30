@echo off
setlocal
title Dragon Mom - Read-only Bedrock Join Probe
echo.
echo Enter the server LAN IP. This probe will sign in and join as a read-only player.
echo It will not move, build, break blocks, chat, or run commands.
echo.
set /p MC_HOST=Server LAN IP: 
if "%MC_HOST%"=="" (
  echo [ERROR] No server IP entered.
  pause
  exit /b 1
)
set /p MC_PORT=Bedrock UDP port [19132]: 
if "%MC_PORT%"=="" set MC_PORT=19132
set "MC_HOST=%MC_HOST%"
set "MC_PORT=%MC_PORT%"
call npm run join-probe
echo.
echo Press any key to close this window.
pause >nul
endlocal
