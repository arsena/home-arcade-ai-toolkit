@echo off
setlocal
rem Lets Windows PowerShell find its own parts, whatever started this file.
set "PSModulePath="
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0skills\arcade-safety\scripts\Set-ArcadeMode.ps1"
echo.
pause
