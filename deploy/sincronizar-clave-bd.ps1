# Ajusta la clave del usuario "deva" de la base de datos a la que indica .env, sin borrar datos.
# Dentro del contenedor de la base se entra sin clave (conexion local), por eso funciona aunque la clave antigua se haya perdido.
# "Continue": Docker escribe su progreso por el canal de errores y PowerShell 5.1 lo trataria como falla.
$ErrorActionPreference = "Continue"
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location $raiz
$clave = ((Select-String -Path ".env" -Pattern '^DB_PASSWORD=(.+)$').Matches | Select-Object -First 1).Groups[1].Value.Trim()
if (-not $clave) { Write-Host " No se encontro DB_PASSWORD en .env"; exit 1 }
if ($clave -notmatch '^[A-Za-z0-9_-]+$') { Write-Host " DB_PASSWORD solo puede tener letras, numeros, guion y guion bajo"; exit 1 }

docker compose up -d db | Out-Null
$lista = $false
for ($i = 0; $i -lt 40; $i++) {
  docker compose exec -T db pg_isready -U deva -d deva *> $null
  if ($LASTEXITCODE -eq 0) { $lista = $true; break }
  Start-Sleep -Seconds 2
}
if (-not $lista) { Write-Host " La base de datos no respondio."; exit 1 }
docker compose exec -T db psql -U deva -d deva -c "ALTER USER deva PASSWORD '$clave';" *> $null
if ($LASTEXITCODE -ne 0) { Write-Host " No se pudo ajustar la clave de la base de datos."; exit 1 }
Write-Host " Clave de la base de datos ajustada (los datos se conservan)."
