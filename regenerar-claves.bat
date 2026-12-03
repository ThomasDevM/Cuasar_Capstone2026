@echo off
chcp 65001 >nul <nul
cd /d "%~dp0"
echo Regenerando claves (los datos no se borran)...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy\regenerar-claves.ps1"
pause
