@echo off
chcp 65001 >nul <nul
title Deva Aesthetic House - Claves por defecto
cd /d "%~dp0"
echo.
echo  Dejando las claves por defecto (los datos NO se borran)...
echo  Requiere Docker Desktop abierto y el sistema iniciado.
echo.
set "CONT="
for /f "delims=" %%i in ('docker ps --format "{{.Names}}" ^| findstr /r "[-_]app[-_]"') do set "CONT=%%i"
if "%CONT%"=="" (
  echo  No se encontro el sistema en ejecucion. Abra Docker Desktop, inicie el sistema con iniciar-docker.bat y repita.
  pause
  exit /b 1
)
docker cp "%~dp0claves-default.mjs" %CONT%:/app/backend/claves-default.mjs
if errorlevel 1 ( echo  No se pudo copiar el script al contenedor. & pause & exit /b 1 )
docker exec %CONT% node claves-default.mjs
if errorlevel 1 ( echo  Ocurrio un error al restablecer las claves. & pause & exit /b 1 )
(
  echo CLAVES - Deva Aesthetic House
  echo.
  echo Direccion ^(Sandra^):   usuario: sandra         clave: Deva2026!
  echo Profesional:          usuario: profesional    clave: Deva2026!
  echo.
  echo El sistema pedira cambiar la clave al primer ingreso.
  echo Direccion de acceso:  http://localhost:3000
) > "%~dp0CLAVES-INICIALES.txt"
echo.
echo  Listo. Usuario: sandra   Clave: Deva2026!   (tambien guardado en CLAVES-INICIALES.txt)
echo  Abra http://localhost:3000
pause
