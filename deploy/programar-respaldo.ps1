# Crea (o actualiza) la tarea de Windows que hace el respaldo cifrado todos los dias a la hora RESPALDO_HORA (21:00 por defecto).
# Si a esa hora el computador estaba apagado, el respaldo se hace apenas se encienda.
$ErrorActionPreference = "Continue"
$raiz = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot "respaldo-comun.ps1")
$hora = Valor-Env "RESPALDO_HORA"; if ($hora -notmatch '^\d{2}:\d{2}$') { $hora = "21:00" }
$proyecto = (Split-Path -Leaf $raiz).ToLower() -replace '[^a-z0-9_-]', ''
$nombre = "Deva - Respaldo diario ($proyecto)"
$script = Join-Path $PSScriptRoot "respaldo.ps1"

$accion = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$script`"" -WorkingDirectory $raiz
$cuando = New-ScheduledTaskTrigger -Daily -At $hora
$opciones = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Hours 1)
Register-ScheduledTask -TaskName $nombre -Action $accion -Trigger $cuando -Settings $opciones -Description "Respaldo cifrado de la base de datos de Deva Aesthetic House ($raiz)" -Force *> $null
if (-not (Get-ScheduledTask -TaskName $nombre -ErrorAction SilentlyContinue)) { Write-Host " No se pudo programar el respaldo diario."; exit 1 }
Write-Host " Respaldo diario programado a las $hora (tarea de Windows: '$nombre')."
exit 0
