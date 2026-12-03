@echo off
chcp 65001 >nul <nul
title Deva Aesthetic House - Cargar datos de prueba
cd /d "%~dp0"
if not exist ".env" (
  echo  No se encontro el archivo .env. Ejecute primero iniciar-docker.bat.
  pause
  exit /b 1
)
echo.
echo  Se cargaran datos de prueba (pacientes, agenda y ventas de ejemplo).
echo  Solo se cargan si el sistema NO tiene pacientes; si ya hay datos, no se toca nada.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$l = Get-Content '.env' | Where-Object { $_ -notmatch '^SEED_DEMO=' }; $l += 'SEED_DEMO=true'; [System.IO.File]::WriteAllLines((Join-Path (Get-Location) '.env'), $l, (New-Object System.Text.UTF8Encoding $false))"
docker compose up -d
if errorlevel 1 (
  echo  Ocurrio un error. Abra Docker Desktop y vuelva a intentar.
  pause
  exit /b 1
)
echo.
echo  Listo. Espere unos segundos y abra http://localhost:3000
echo  Usuarios de prueba: fmunoz, dtorres, mrojas, pcontreras  (clave Deva2026!)
echo  Sandra conserva su clave actual.
pause
