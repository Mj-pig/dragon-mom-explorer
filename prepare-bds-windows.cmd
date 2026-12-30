@echo off
setlocal
title Prepare Bedrock Dedicated Server 1.26.70.3
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\prepare-bds-windows.ps1"
if errorlevel 1 (
  echo.
  echo Preparation did not complete. Read the message above.
  pause
)
endlocal
