# Respaldo cifrado de la base de datos. Lo ejecuta a diario la tarea programada (y respaldar-ahora.bat).
# Copia completa con pg_dump, verificada con pg_restore, cifrada con AES-256 y firmada; conserva RESPALDO_DIAS dias (minimo 7 archivos).
param([string]$Sufijo = "")
# "Continue": Docker escribe su progreso por el canal de errores y PowerShell 5.1 lo trataria como falla.
$ErrorActionPreference = "Continue"
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location $raiz
. (Join-Path $PSScriptRoot "respaldo-comun.ps1")

$carpeta = Carpeta-Respaldos
$clave = Clave-Respaldos
$dias = [int](Valor-Env "RESPALDO_DIAS"); if ($dias -lt 1) { $dias = 30 }
$fecha = Get-Date -Format "yyyy-MM-dd_HHmm"
$nombre = "deva_$fecha$Sufijo.dvb"
$temporal = Join-Path $env:TEMP "deva_respaldo_$([guid]::NewGuid().ToString('N')).dump"

docker info *> $null
if ($LASTEXITCODE -ne 0) { Registrar $carpeta "ERROR: Docker Desktop no esta abierto. No se hizo el respaldo."; exit 1 }

try {
  docker compose exec -T db pg_dump -U deva -d deva -Fc -f /tmp/deva_respaldo.dump *> $null
  if ($LASTEXITCODE -ne 0) { Registrar $carpeta "ERROR: la base de datos no respondio (pg_dump). No se hizo el respaldo."; exit 1 }
  # Comprueba que la copia se pueda leer antes de darla por buena.
  docker compose exec -T db pg_restore -l /tmp/deva_respaldo.dump *> $null
  if ($LASTEXITCODE -ne 0) { Registrar $carpeta "ERROR: la copia generada no es valida. No se hizo el respaldo."; exit 1 }
  docker compose cp db:/tmp/deva_respaldo.dump $temporal *> $null
  if ($LASTEXITCODE -ne 0 -or -not (Test-Path $temporal)) { Registrar $carpeta "ERROR: no se pudo copiar el respaldo desde Docker."; exit 1 }

  Cifrar-Archivo $temporal (Join-Path $carpeta $nombre) $clave
  $kb = [math]::Round((Get-Item (Join-Path $carpeta $nombre)).Length / 1KB)
  Registrar $carpeta "OK: respaldo $nombre ($kb KB) en $carpeta"
}
finally {
  # La copia sin cifrar nunca queda en el disco ni dentro del contenedor.
  if (Test-Path $temporal) { Remove-Item $temporal -Force }
  docker compose exec -T db rm -f /tmp/deva_respaldo.dump *> $null
}

# Rotacion: borra los de mas de $dias dias, pero siempre deja al menos los 7 mas recientes.
$todos = @(Get-ChildItem -Path $carpeta -Filter "deva_*.dvb" | Sort-Object LastWriteTime -Descending)
$viejos = $todos | Select-Object -Skip 7 | Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-$dias) }
foreach ($v in $viejos) { Remove-Item $v.FullName -Force; Registrar $carpeta "Eliminado por antiguedad: $($v.Name)" }
exit 0
