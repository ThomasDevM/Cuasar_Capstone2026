# Se ejecuta cuando no hay .env. Si en este equipo ya existe la base de datos de una instalacion anterior
# (misma carpeta), pregunta si conservarla o empezar de cero, en vez de fallar por clave distinta.
# "Continue": Docker escribe su progreso por el canal de errores y PowerShell 5.1 lo trataria como falla.
$ErrorActionPreference = "Continue"
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location $raiz
$crearEnv = Join-Path $PSScriptRoot "crear-env.ps1"
# Si no llega respuesta (entrada cerrada), se detiene en vez de preguntar para siempre.
function Leer([string]$texto) {
  Write-Host -NoNewline $texto; $r = [Console]::In.ReadLine()
  if ($null -eq $r) { Write-Host ""; Write-Host " No se recibio respuesta. Abra iniciar-docker.bat con doble clic y responda en la ventana."; exit 1 }
  $r.Trim()
}

# Docker nombra la base segun la carpeta: minusculas y solo letras, numeros, guion y guion bajo.
$proyecto = (Split-Path -Leaf $raiz).ToLower() -replace '[^a-z0-9_-]', ''
$volumen = "${proyecto}_pgdata"
$existe = @(docker volume ls -q) -contains $volumen
if (-not $existe) { & $crearEnv; exit 0 }

Write-Host ""
Write-Host " Se encontro una base de datos de una instalacion anterior en este computador."
Write-Host "   1) Conservar esos datos (pacientes, citas, ventas)"
Write-Host "   2) Empezar de cero (se borran los datos anteriores)"
$op = ""; $intentos = 0
while ($op -ne "1" -and $op -ne "2") {
  if ($intentos -ge 5) { Write-Host " Sin una opcion valida. No se cambio nada."; exit 1 }
  $op = Leer " Elija 1 o 2: "; $intentos++
}

if ($op -eq "2") {
  $ok = Leer " Se borraran TODOS los datos anteriores. Escriba SI para confirmar: "
  if ($ok -ne "SI") { Write-Host " Cancelado: no se borro nada."; exit 1 }
  # docker compose exige estas variables aunque solo vaya a borrar; sus valores no importan aqui.
  $env:DB_PASSWORD = "x"; $env:JWT_SECRET = "x"; $env:ADMIN_PASSWORD = "x"; $env:PROFESIONAL_PASSWORD = "x"
  docker compose down -v *> $null
  if (@(docker volume ls -q) -contains $volumen) { Write-Host " No se pudo borrar la base anterior. No se cambio nada."; exit 1 }
  Remove-Item Env:DB_PASSWORD, Env:JWT_SECRET, Env:ADMIN_PASSWORD, Env:PROFESIONAL_PASSWORD
  Write-Host " Datos anteriores borrados."
  & $crearEnv; exit 0
}

& $crearEnv -Conservando
& (Join-Path $PSScriptRoot "sincronizar-clave-bd.ps1")
if ($LASTEXITCODE -ne 0) { exit 1 }
# Las claves nuevas de Sandra y profesional no aplican: los usuarios ya existen en la base conservada.
$puerto = ((Select-String -Path ".env" -Pattern '^PUERTO=(\d+)').Matches | Select-Object -First 1).Groups[1].Value
if (-not $puerto) { $puerto = "3000" }
$texto = @("CLAVES - Deva Aesthetic House", "", "Se conservo la base de datos de la instalacion anterior.",
  "Ingrese con los mismos usuarios y claves que usaba antes.", "", "Direccion de acceso:  http://localhost:$puerto")
[System.IO.File]::WriteAllLines((Join-Path $raiz "CLAVES-INICIALES.txt"), $texto, (New-Object System.Text.UTF8Encoding $false))
Write-Host " Se conservaron los datos. Use los usuarios y claves de la instalacion anterior."
