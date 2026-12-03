@echo off
chcp 65001 >nul <nul
title Deva Aesthetic House - Respaldo
cd /d "%~dp0"
echo.
echo  Haciendo un respaldo cifrado de la base de datos...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy\respaldo.ps1"
echo.
pause
