@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy_wp_to_usbweb.ps1" %*
endlocal
