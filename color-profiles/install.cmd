@echo off
rem Install external monitor ICC profiles - requires administrator rights.
rem Right-click this file and choose "Run as administrator".
chcp 65001 >nul
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-profiles.ps1" %*
echo.
pause
