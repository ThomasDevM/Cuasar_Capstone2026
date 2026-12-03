# Crea el archivo .env con claves seguras generadas al azar y guarda las claves iniciales en CLAVES-INICIALES.txt
param([switch]$Conservando)   # -Conservando: se conserva una base existente, no se pregunta ni se cargan datos de prueba
$ErrorActionPreference = "Stop"
$raiz = Split-Path -Parent $PSScriptRoot
$rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
function Hex([int]$n) { $b = New-Object byte[] $n; $rng.GetBytes($b); ($b | ForEach-Object { $_.ToString("x2") }) -join "" }
function Clave([int]$n) {
  $c = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789"; $b = New-Object byte[] $n; $rng.GetBytes($b)
  -join ($b | ForEach-Object { $c[$_ % $c.Length] })
}
# Claves de ingreso iniciales comunes a todas las instalaciones (el sistema obliga a cambiarlas al primer ingreso).
# Las claves internas (base de datos y sesiones) siguen siendo al azar en cada computador.
$inicial = "Deva2026!"
$demo = $false
if (-not $Conservando) {
  # Pregunta si se cargan datos de prueba o se deja el sistema vacio. Sin respuesta (entrada cerrada) o Enter: datos de prueba.
  Write-Host ""
  Write-Host " Datos iniciales del sistema:"
  Write-Host "   1) Con datos de prueba (pacientes, agenda y ventas de ejemplo, para probar o mostrar el sistema)"
  Write-Host "   2) Vacio (para empezar a usarlo en el centro)"
  $demo = $true; $op = ""; $intentos = 0
  while ($op -ne "1" -and $op -ne "2") {
    Write-Host -NoNewline " Elija 1 o 2 [1]: "; $r = [Console]::In.ReadLine()
    if ($null -eq $r -or $r.Trim() -eq "") { $op = "1"; break }
    $op = $r.Trim(); $intentos++
    if ($intentos -ge 5) { $op = "1" }
  }
  if ($op -eq "2") { $demo = $false }
}
$valores = @{ DB_PASSWORD = (Hex 16); JWT_SECRET = (Hex 48); ADMIN_PASSWORD = $inicial; PROFESIONAL_PASSWORD = $inicial; SEED_DEMO = $(if ($demo) { "true" } else { "false" }) }
$lineas = Get-Content (Join-Path $raiz ".env.example") | ForEach-Object {
  $l = $_
  foreach ($k in $valores.Keys) { if ($l -match "^$k=") { $l = "$k=" + $valores[$k] } }
  $l
}
$utf8 = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllLines((Join-Path $raiz ".env"), $lineas, $utf8)
# Puerto real de esta instalacion (puede no ser 3000).
$puerto = ($lineas | Where-Object { $_ -match '^PUERTO=(\d+)' } | ForEach-Object { $Matches[1] } | Select-Object -First 1)
if (-not $puerto) { $puerto = "3000" }
# Cada linea va entre parentesis: sin ellos, PowerShell separa los textos unidos con "+" en lineas distintas.
$texto = @(
  "CLAVES INICIALES - Deva Aesthetic House",
  "(Son las mismas en todas las instalaciones nuevas: el sistema obliga a cambiarlas al primer ingreso)",
  "",
  ("Direccion (Sandra):   usuario: sandra         clave: " + $valores.ADMIN_PASSWORD + "   (debe cambiarla al primer ingreso)"),
  $(if ($demo) { "Profesionales de prueba:  fmunoz, dtorres, mrojas, pcontreras   clave: Deva2026!" } else { "Profesional:          usuario: profesional    clave: " + $valores.PROFESIONAL_PASSWORD + "   (debe cambiarla al primer ingreso)" }),
  $(if ($demo) { "Datos: con datos de prueba (pacientes, agenda y ventas de ejemplo)" } else { "Datos: sistema vacio" }),
  "",
  ("Direccion de acceso:  http://localhost:" + $puerto)
)
[System.IO.File]::WriteAllLines((Join-Path $raiz "CLAVES-INICIALES.txt"), $texto, $utf8)
Write-Host "Configuracion creada. Las claves iniciales estan en CLAVES-INICIALES.txt"
