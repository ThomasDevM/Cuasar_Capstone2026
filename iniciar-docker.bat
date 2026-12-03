@echo off
chcp 65001 >nul <nul
title Deva Aesthetic House - Instalacion con Docker
cd /d "%~dp0"

where docker >nul 2>nul
if errorlevel 1 (
  echo.
  echo  No se encontro Docker en este equipo.
  echo  Instale "Docker Desktop" desde https://www.docker.com/products/docker-desktop
  echo  reinicie el computador, abra Docker Desktop y vuelva a abrir este archivo.
  echo.
  pause
  exit /b 1
)
docker info >nul 2>nul
if errorlevel 1 (
  echo.
  echo  Docker Desktop esta instalado pero no esta en ejecucion.
  echo  Abralo, espere a que diga "Engine running" y vuelva a abrir este archivo.
  echo.
  pause
  exit /b 1
)

if not exist ".env" (
  echo  Preparando la configuracion...
  rem Si ya hay una base de datos de una instalacion anterior, pregunta si conservarla o empezar de cero.
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy\preparar-instalacion.ps1"
  if errorlevel 1 (
    echo  No se pudo preparar la configuracion. Siga el paso a paso manual del README.
    pause
    exit /b 1
  )
)

echo.
echo  Construyendo e iniciando el sistema. La primera vez demora entre 5 y 10 minutos...
docker compose up -d --build
if errorlevel 1 (
  echo.
  echo  Ocurrio un error al iniciar. Revise los mensajes de arriba o la seccion "Solucion de problemas" del README.
  pause
  exit /b 1
)

echo.
rem Comprueba que responda; si la base tiene otra clave, la ajusta sola sin borrar datos.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy\verificar-inicio.ps1"
if errorlevel 1 (
  pause
  exit /b 1
)
rem Programa (o actualiza) el respaldo cifrado diario en el Programador de tareas de Windows.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy\programar-respaldo.ps1"
pause
