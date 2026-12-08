@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync-saves.ps1" %*
pause
