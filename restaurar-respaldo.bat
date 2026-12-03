@echo off
chcp 65001 >nul <nul
title Deva Aesthetic House - Restaurar respaldo
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy\restaurar.ps1"
echo.
pause
