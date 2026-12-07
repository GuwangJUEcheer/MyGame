@echo off
if not exist "%~dp0tools\game_launcher.ps1" (
  echo Please extract the ENTIRE zip to a normal folder first, then double-click this file again.
  pause
  exit /b 1
)
start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0tools\game_launcher.ps1"
