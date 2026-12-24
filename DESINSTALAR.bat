@echo off
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0_tools\instalador.ps1" -Accion desinstalar
pause
