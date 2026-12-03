# Restaura un respaldo cifrado (.dvb). Pide confirmacion y antes guarda un respaldo de los datos actuales.
param([string]$Archivo = "")
$ErrorActionPreference = "Continue"
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location $raiz
. (Join-Path $PSScriptRoot "respaldo-comun.ps1")
function Leer([string]$texto) {
  Write-Host -NoNewline $texto; $r = [Console]::In.ReadLine()
  if ($null -eq $r) { Write-Host ""; Write-Host " No se recibio respuesta. No se cambio nada."; exit 1 }
  $r.Trim()
}

$clave = Valor-Env "RESPALDO_CLAVE"
if (-not $clave) { Write-Host " Falta RESPALDO_CLAVE en .env (esta en CLAVE-RESPALDOS.txt). No se puede abrir el respaldo."; exit 1 }
$carpeta = Carpeta-Respaldos

if (-not $Archivo) {
  $lista = @(Get-ChildItem -Path $carpeta -Filter "deva_*.dvb" | Sort-Object LastWriteTime -Descending | Select-Object -First 15)
  if ($lista.Count -eq 0) { Write-Host " No hay respaldos en $carpeta"; exit 1 }
  Write-Host ""; Write-Host " Respaldos disponibles (el 1 es el mas reciente):"
  for ($i = 0; $i -lt $lista.Count; $i++) { Write-Host ("   {0,2}) {1}   ({2:dd-MM-yyyy HH:mm})" -f ($i + 1), $lista[$i].Name, $lista[$i].LastWriteTime) }
  $n = 0; [int]::TryParse((Leer " Numero del respaldo a restaurar: "), [ref]$n) | Out-Null
  if ($n -lt 1 -or $n -gt $lista.Count) { Write-Host " Numero no valido. No se cambio nada."; exit 1 }
  $Archivo = $lista[$n - 1].FullName
}
if (-not (Test-Path $Archivo)) { Write-Host " No existe el archivo $Archivo"; exit 1 }

Write-Host ""
$ok = Leer " Se reemplazaran TODOS los datos actuales por los de $(Split-Path -Leaf $Archivo). Escriba SI para confirmar: "
if ($ok -ne "SI") { Write-Host " Cancelado: no se cambio nada."; exit 1 }

$temporal = Join-Path $env:TEMP "deva_restaurar_$([guid]::NewGuid().ToString('N')).dump"
try {
  if (-not (Descifrar-Archivo $Archivo $temporal $clave)) {
    Write-Host " No se pudo abrir el respaldo: el archivo esta danado o fue alterado, o la clave no corresponde. No se cambio nada."; exit 1
  }
  docker compose up -d db *> $null
  for ($i = 0; $i -lt 40; $i++) { docker compose exec -T db pg_isready -U deva -d deva *> $null; if ($LASTEXITCODE -eq 0) { break }; Start-Sleep 2 }

  Write-Host " Guardando primero un respaldo de los datos actuales..."
  $inicio = Get-Date
  $global:LASTEXITCODE = 1   # si el script ni siquiera llega a correr, no debe quedar un "0" anterior
  & (Join-Path $PSScriptRoot "respaldo.ps1") -Sufijo "_antes-de-restaurar"
  # Se exige el archivo nuevo, no solo el codigo de salida: sin respaldo previo no se toca nada.
  $previo = Get-ChildItem -Path $carpeta -Filter "deva_*_antes-de-restaurar.dvb" -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -ge $inicio.AddSeconds(-5) }
  if (-not $? -or $LASTEXITCODE -ne 0 -or -not $previo) { Write-Host " No se pudo respaldar lo actual. Por seguridad no se restauro nada."; exit 1 }

  docker compose stop app *> $null
  docker compose cp $temporal db:/tmp/deva_restaurar.dump *> $null
  # Una sola transaccion: si algo falla, la base queda como estaba.
  docker compose exec -T db pg_restore -U deva -d deva --clean --if-exists --no-owner --single-transaction /tmp/deva_restaurar.dump *> $null
  $resultado = $LASTEXITCODE
  docker compose exec -T db rm -f /tmp/deva_restaurar.dump *> $null
  docker compose up -d app *> $null
  if ($resultado -ne 0) { Registrar $carpeta "ERROR: no se pudo restaurar $(Split-Path -Leaf $Archivo). Los datos quedaron como estaban."; exit 1 }
  $pacientes = (docker compose exec -T db psql -U deva -d deva -tAc "SELECT count(*) FROM pacientes" 2>$null | Out-String).Trim()
  Registrar $carpeta "OK: restaurado $(Split-Path -Leaf $Archivo) ($pacientes pacientes)"
}
catch {
  Write-Host " Ocurrio un error inesperado: $($_.Exception.Message)"
  Write-Host " La restauracion usa una sola transaccion: si no termino, la base quedo como estaba."
  exit 1
}
finally {
  if (Test-Path $temporal) { Remove-Item $temporal -Force }
}
exit 0
