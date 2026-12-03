# Restablece las claves de Sandra y del profesional (sin borrar datos) y las guarda en CLAVES-INICIALES.txt.
# Requiere que el sistema este iniciado (docker compose up -d). Las claves son temporales: el sistema pide cambiarlas al ingresar.
$ErrorActionPreference = "Stop"
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location $raiz
$usuarios = @("sandra", "profesional")
$lineas = @("CLAVES - Deva Aesthetic House", "", "Claves temporales regeneradas el $(Get-Date -Format 'yyyy-MM-dd HH:mm'). El sistema pedira cambiarlas al ingresar.", "", "Direccion de acceso:  http://localhost:3000", "")
foreach ($u in $usuarios) {
    $salida = (docker compose exec -T app node dist/cli/restablecer-clave.js $u 2>&1) | Out-String
    if ($salida -match 'Clave temporal para "([^"]+)": (\S+)') { $lineas += "Usuario: $($Matches[1])    Clave: $($Matches[2])" }
    else { $lineas += "Usuario: $u    (no se pudo restablecer: $($salida.Trim()))" }
}
[System.IO.File]::WriteAllLines((Join-Path $raiz "CLAVES-INICIALES.txt"), $lineas, (New-Object System.Text.UTF8Encoding $false))
$lineas | ForEach-Object { Write-Host $_ }
Write-Host ""
Write-Host "Listo. Tambien quedaron guardadas en CLAVES-INICIALES.txt"
