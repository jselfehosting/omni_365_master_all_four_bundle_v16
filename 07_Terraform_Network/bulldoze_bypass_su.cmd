@echo off
setlocal
set OMNI_BYPASS_SU=1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bulldoze_and_terraform.ps1" -BypassSu %*
endlocal
