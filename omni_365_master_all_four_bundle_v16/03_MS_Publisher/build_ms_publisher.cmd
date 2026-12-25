@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build_ms_publisher.ps1"
pause
endlocal
