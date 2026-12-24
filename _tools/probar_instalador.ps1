# Prueba el instalador contra un juego de mentira. Uso: powershell -ExecutionPolicy Bypass -File _tools/probar_instalador.ps1
$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
$t = Join-Path ([IO.Path]::GetTempPath()) "ia asa $([guid]::NewGuid().ToString('N').Substring(0,6))"
$ac = Join-Path $t 'Steam Library/assettocorsa'; $pista = Join-Path $ac 'content/tracks/asa26'
foreach ($d in 'content/cars', 'content/tracks/asa26/ai', 'content/tracks/asa26/data') { New-Item -ItemType Directory -Force -Path (Join-Path $ac $d) | Out-Null }
$surf = Join-Path $pista 'data/surfaces.ini'; $linea = Join-Path $pista 'ai/fast_lane.ai'
$orig = "[SURFACE_0]`r`nKEY=ROAD`r`nWAV_PITCH=1`r`n`r`n[SURFACE_1]`r`nWAV_PITCH=1`r`n; pi$([char]0xF1)a`r`n"
[IO.File]::WriteAllText($surf, $orig, [Text.Encoding]::GetEncoding(28591)); [IO.File]::WriteAllText($linea, 'linea original')
$exe = (Get-Process -Id $PID).Path
function Correr($accion) {
  & $exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'instalador.ps1') -Accion $accion -Ruta $ac
  if ($LASTEXITCODE) { throw "$accion falló" }
}
function Exigir($ok, $que) { if (-not $ok) { throw "FALLA: $que" }; Write-Host "  ok: $que" }
$h0 = (Get-FileHash $surf).Hash; $l0 = (Get-FileHash $linea).Hash
$mem = Join-Path $raiz 'ruta-ac.txt'; $previa = $null; if (Test-Path $mem) { $previa = [IO.File]::ReadAllBytes($mem) }
try {
  Correr instalar
  $s = [IO.File]::ReadAllText($surf, [Text.Encoding]::GetEncoding(28591))
  Exigir ($s -match '\[SURFACE_0\]\r\nKEY=ROAD\r\nWAV_PITCH=extended-0') 'activa la fisica extendida'
  Exigir ($s -match '\[SURFACE_1\]\r\nWAV_PITCH=1') 'no toca las otras superficies'
  Exigir ($s -match '\[_SCRIPTING_PHYSICS\]\r\nALLOW_APPS=1') 'autoriza la app'
  Exigir (Test-Path (Join-Path $ac 'apps/lua/IA_ASA_Clase1/nucleo/decision.lua')) 'copia la app'
  $h1 = (Get-FileHash $surf).Hash
  Correr instalar
  Exigir ((Get-FileHash $surf).Hash -eq $h1) 'reinstalar no duplica cambios'
  Exigir ((Get-FileHash "$surf.original").Hash -eq $h0) 'el respaldo sigue siendo el original'
  Correr desinstalar
  Exigir ((Get-FileHash $surf).Hash -eq $h0 -and (Get-FileHash $linea).Hash -eq $l0) 'desinstalar restaura byte a byte'
  Exigir (-not (Test-Path (Join-Path $ac 'apps/lua/IA_ASA_Clase1'))) 'desinstalar borra la app'
  Write-Host 'Instalador: pass' -ForegroundColor Green
} finally {
  Remove-Item -LiteralPath $t -Recurse -Force
  if ($previa) { [IO.File]::WriteAllBytes($mem, $previa) } elseif (Test-Path $mem) { Remove-Item $mem }
}
