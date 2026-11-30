@echo off
rem Switch external monitor ICC profile - no administrator rights needed.
chcp 65001 >nul
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0switch-profile.ps1" %*
echo.
pause
