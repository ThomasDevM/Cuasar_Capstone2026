# Funciones comunes de respaldo y restauracion: configuracion, clave de respaldos y cifrado.
# Cifrado: AES-256-CBC + HMAC-SHA256 (cifrar y luego firmar). Clave derivada con PBKDF2-SHA256 (200.000 iteraciones).
# Formato del archivo .dvb: "DEVA1" | sal (16) | iv (16) | datos cifrados | hmac (32).

function Valor-Env([string]$nombre) {
  $m = (Select-String -Path (Join-Path $raiz ".env") -Pattern "^$nombre=(.*)$" -ErrorAction SilentlyContinue).Matches | Select-Object -First 1
  if ($m) { $m.Groups[1].Value.Trim().Trim('"') } else { "" }
}

function Registrar([string]$carpeta, [string]$texto) {
  $linea = "{0}  {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $texto
  Add-Content -Path (Join-Path $carpeta "registro-respaldos.txt") -Value $linea -Encoding UTF8
  Write-Host " $texto"
}

function Carpeta-Respaldos {
  $c = Valor-Env "RESPALDO_CARPETA"
  if (-not $c) { $c = Join-Path $raiz "respaldos" }
  New-Item -ItemType Directory -Force -Path $c | Out-Null
  return $c
}

# La clave se crea una sola vez: queda en .env y en CLAVE-RESPALDOS.txt, que hay que guardar fuera del computador.
function Clave-Respaldos {
  $clave = Valor-Env "RESPALDO_CLAVE"
  if ($clave) { return $clave }
  $b = New-Object byte[] 32; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b)
  $clave = ($b | ForEach-Object { $_.ToString("x2") }) -join ""
  Add-Content -Path (Join-Path $raiz ".env") -Value "`r`n# Clave para abrir los respaldos cifrados (no la pierda: sin ella no se pueden restaurar)`r`nRESPALDO_CLAVE=$clave" -Encoding ASCII
  $texto = @("CLAVE DE LOS RESPALDOS - Deva Aesthetic House", "",
    "Sin esta clave los respaldos NO se pueden abrir. Guarde una copia FUERA de este computador",
    "(por ejemplo, impresa en un lugar seguro o en el gestor de claves del centro).", "",
    "RESPALDO_CLAVE=$clave", "",
    "Para restaurar en otro computador, agregue esa linea al archivo .env antes de usar restaurar-respaldo.bat.")
  [IO.File]::WriteAllLines((Join-Path $raiz "CLAVE-RESPALDOS.txt"), $texto, (New-Object Text.UTF8Encoding $false))
  Write-Host " Se creo la clave de respaldos. Guarde CLAVE-RESPALDOS.txt fuera de este computador."
  return $clave
}

function Derivar-Claves([string]$clave, [byte[]]$sal) {
  $kdf = New-Object Security.Cryptography.Rfc2898DeriveBytes($clave, $sal, 200000, [Security.Cryptography.HashAlgorithmName]::SHA256)
  $k = $kdf.GetBytes(64); $kdf.Dispose()
  return @{ Cifrado = [byte[]]$k[0..31]; Firma = [byte[]]$k[32..63] }
}

function Cifrar-Archivo([string]$origen, [string]$destino, [string]$clave) {
  $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
  $sal = New-Object byte[] 16; $iv = New-Object byte[] 16; $rng.GetBytes($sal); $rng.GetBytes($iv)
  $k = Derivar-Claves $clave $sal
  $aes = [Security.Cryptography.Aes]::Create(); $aes.KeySize = 256; $aes.Key = $k.Cifrado; $aes.IV = $iv
  $aes.Mode = [Security.Cryptography.CipherMode]::CBC; $aes.Padding = [Security.Cryptography.PaddingMode]::PKCS7
  $datos = [IO.File]::ReadAllBytes($origen)
  $cifrado = $aes.CreateEncryptor().TransformFinalBlock($datos, 0, $datos.Length)
  $ms = New-Object IO.MemoryStream
  $cab = [Text.Encoding]::ASCII.GetBytes("DEVA1")
  $ms.Write($cab, 0, $cab.Length); $ms.Write($sal, 0, 16); $ms.Write($iv, 0, 16); $ms.Write($cifrado, 0, $cifrado.Length)
  $cuerpo = $ms.ToArray()
  $mac = (New-Object Security.Cryptography.HMACSHA256(, $k.Firma)).ComputeHash($cuerpo)
  $ms.Write($mac, 0, 32)
  [IO.File]::WriteAllBytes($destino, $ms.ToArray())
  $aes.Dispose(); $ms.Dispose()
}

# Devuelve $true si pudo descifrar; $false si el archivo esta danado, fue alterado o la clave no corresponde.
function Descifrar-Archivo([string]$origen, [string]$destino, [string]$clave) {
  $todo = [IO.File]::ReadAllBytes($origen)
  if ($todo.Length -lt 5 + 16 + 16 + 16 + 32) { return $false }
  if ([Text.Encoding]::ASCII.GetString($todo, 0, 5) -ne "DEVA1") { return $false }
  $sal = [byte[]]$todo[5..20]; $iv = [byte[]]$todo[21..36]
  $k = Derivar-Claves $clave $sal
  $largo = $todo.Length - 32
  $mac = (New-Object Security.Cryptography.HMACSHA256(, $k.Firma)).ComputeHash($todo, 0, $largo)
  $dif = 0; for ($i = 0; $i -lt 32; $i++) { $dif = $dif -bor ($mac[$i] -bxor $todo[$largo + $i]) }   # comparacion en tiempo constante
  if ($dif -ne 0) { return $false }
  $aes = [Security.Cryptography.Aes]::Create(); $aes.KeySize = 256; $aes.Key = $k.Cifrado; $aes.IV = $iv
  $aes.Mode = [Security.Cryptography.CipherMode]::CBC; $aes.Padding = [Security.Cryptography.PaddingMode]::PKCS7
  $plano = $aes.CreateDecryptor().TransformFinalBlock($todo, 37, $largo - 37)
  [IO.File]::WriteAllBytes($destino, $plano); $aes.Dispose()
  return $true
}
