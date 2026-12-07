@echo off
title Instalar Registro de Vuelo Aeroinnova
echo.
echo  Instalando "Registro de Vuelo Aeroinnova" en este computador...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$m='#'+'PS'+'#'; iex ((Get-Content -Raw -Encoding UTF8 -LiteralPath '%~f0') -split $m)[1]"
echo.
pause
exit /b
#PS#
$ErrorActionPreference = 'Stop'
$nombre = 'Registro de Vuelo Aeroinnova'
$url    = 'https://script.google.com/macros/s/AKfycbwv68gs4kNGRpJ3AMUH4tQ3a2-Tl86E_lfMSGFp6m348dQAIfVJ9p4tRarqEoh4LKI4/exec'
$dir    = Join-Path $env:LOCALAPPDATA 'RegistroVueloAeroinnova'
$ico    = Join-Path $dir 'registro-vuelo.ico'
$perfil = Join-Path $dir 'perfil-edge'
New-Item -ItemType Directory -Force -Path $dir | Out-Null

# Icono de Aeroinnova (si no se puede descargar, queda el icono de Edge)
try {
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  Invoke-WebRequest -UseBasicParsing -Uri 'https://aeroinnova.github.io/vuelos/registro-vuelo.ico' -OutFile $ico
} catch { Write-Host '  (No se pudo descargar el icono; se usara el de Edge)' }

# Microsoft Edge
$edge = $null
foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe') {
  try { $v = (Get-ItemProperty -Path $k -ErrorAction Stop).'(default)'; if ($v -and (Test-Path $v)) { $edge = $v; break } } catch {}
}
if (-not $edge) { foreach ($p in "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe","$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") { if (Test-Path $p) { $edge = $p; break } } }
if (-not $edge) { Write-Host '  No se encontro Microsoft Edge. Instalalo desde microsoft.com/edge y vuelve a ejecutar este archivo.'; return }

# Accesos directos: escritorio y menu Inicio. Usa un perfil de Edge propio del Registro,
# asi la app solo conoce la cuenta de Google con que se inicia sesion ahi (no mezcla cuentas personales).
$argumentos = "--app=$url --user-data-dir=""$perfil"" --no-first-run --no-default-browser-check --window-size=1400,900"
$ws = New-Object -ComObject WScript.Shell
$destinos = @([Environment]::GetFolderPath('Desktop'), (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'))
foreach ($d in $destinos) {
  $lnk = $ws.CreateShortcut((Join-Path $d "$nombre.lnk"))
  $lnk.TargetPath = $edge
  $lnk.Arguments = $argumentos
  $lnk.WorkingDirectory = $dir
  if (Test-Path $ico) { $lnk.IconLocation = "$ico,0" }
  $lnk.Description = $nombre
  $lnk.Save()
}
Write-Host ''
Write-Host '  Listo. Se creo el icono "Registro de Vuelo Aeroinnova" en el escritorio y en el menu Inicio.'
Write-Host '  La primera vez inicia sesion con tu cuenta de Google y autoriza la app.'
Write-Host '  Para anclarlo a la barra de tareas: abrelo, clic derecho en su icono de la barra > Anclar.'
Start-Process -FilePath $edge -ArgumentList $argumentos
