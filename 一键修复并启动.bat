@echo off
if not exist "%~dp0tools\fix_and_start.ps1" (
  echo Please extract the ENTIRE zip to a normal folder first, then double-click this file again.
  pause
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\fix_and_start.ps1"
pause
