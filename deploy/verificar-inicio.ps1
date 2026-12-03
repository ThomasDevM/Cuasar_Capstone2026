# Espera a que el sistema responda. Si la base rechaza la clave (error 28P01), la ajusta al .env y reintenta.
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location $raiz
$puerto = ((Select-String -Path ".env" -Pattern '^PUERTO=(\d+)').Matches | Select-Object -First 1).Groups[1].Value
if (-not $puerto) { $puerto = "3000" }
$url = "http://localhost:$puerto"

# Devuelve "ok", "clave" (la base rechaza la clave) o "tiempo" (no respondio).
function Esperar([int]$segundos) {
  $desde = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
  for ($i = 0; $i -lt ($segundos / 3); $i++) {
    try { if ((Invoke-WebRequest -UseBasicParsing -TimeoutSec 3 "$url/api/v1/health").StatusCode -eq 200) { return "ok" } } catch {}
    if ($i -ge 3) {
      $log = (docker compose logs --since $desde app 2>&1 | Out-String)
      if ($log -match '28P01|password authentication failed') { return "clave" }
    }
    Start-Sleep -Seconds 3
  }
  return "tiempo"
}

Write-Host " Esperando a que el sistema responda..."
$r = Esperar 150
if ($r -eq "clave") {
  Write-Host " La base de datos tenia otra clave. Ajustandola automaticamente (sin borrar datos)..."
  & (Join-Path $PSScriptRoot "sincronizar-clave-bd.ps1")
  if ($LASTEXITCODE -ne 0) { exit 1 }
  docker compose restart app *> $null
  $r = Esperar 120
  if ($r -eq "ok") {
    # Las claves de CLAVES-INICIALES.txt no aplican: los usuarios ya existian en la base conservada.
    $texto = @("CLAVES - Deva Aesthetic House", "", "Se conservo la base de datos de la instalacion anterior.",
      "Ingrese con los mismos usuarios y claves que usaba antes.", "", "Direccion de acceso:  $url")
    [System.IO.File]::WriteAllLines((Join-Path $raiz "CLAVES-INICIALES.txt"), $texto, (New-Object System.Text.UTF8Encoding $false))
    Write-Host ""
    Write-Host " Listo. El sistema esta funcionando en $url"
    Write-Host " Se conservaron los datos: ingrese con los usuarios y claves de la instalacion anterior."
    if (-not $env:DEVA_NO_ABRIR) { Start-Process $url }
    exit 0
  }
}
if ($r -ne "ok") {
  Write-Host ""
  Write-Host " El sistema no respondio. Revise que Docker Desktop este abierto y vuelva a abrir iniciar-docker.bat."
  exit 1
}
Write-Host ""
Write-Host " Listo. El sistema esta funcionando en $url"
Write-Host " Las claves estan en el archivo CLAVES-INICIALES.txt (cambielas al ingresar)."
if (-not $env:DEVA_NO_ABRIR) { Start-Process $url }
exit 0
