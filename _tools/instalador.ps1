# SPDX-License-Identifier: GPL-3.0-only
# Instala, desinstala o trae el informe del mod. Lo llaman los .bat de la raíz.
param([ValidateSet('instalar','desinstalar','informe')][string]$Accion = 'instalar', [string]$Ruta = '', [string]$Logs = '')
$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
$app = 'IA_ASA_Clase1'
$archivos = 'ai/fast_lane.ai', 'data/surfaces.ini'
$memoria = Join-Path $raiz 'ruta-ac.txt'

function EsJuego($r) { $r -and [IO.Directory]::Exists([IO.Path]::Combine($r, 'content', 'tracks')) -and [IO.Directory]::Exists([IO.Path]::Combine($r, 'content', 'cars')) }
function Huella($f) { (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash }

function BuscarJuego {
  if ($Ruta) { if (EsJuego $Ruta) { return $Ruta } throw "En '$Ruta' no está Assetto Corsa." }
  if (Test-Path -LiteralPath $memoria) {
    $r = (Get-Content -LiteralPath $memoria -Encoding UTF8 -TotalCount 1)
    if (EsJuego $r) { return $r }
  }
  # Steam guarda en libraryfolders.vdf todas las carpetas donde instala juegos
  $steam = @()
  foreach ($k in @(@('HKCU:\Software\Valve\Steam','SteamPath'), @('HKLM:\SOFTWARE\WOW6432Node\Valve\Steam','InstallPath'))) {
    try { $steam += (Get-ItemProperty -Path $k[0] -ErrorAction Stop).($k[1]) } catch {}
  }
  $bibliotecas = @($steam)
  foreach ($s in $steam) {
    $vdf = [IO.Path]::Combine($s, 'steamapps', 'libraryfolders.vdf')
    if (Test-Path -LiteralPath $vdf) {
      foreach ($m in [regex]::Matches((Get-Content -LiteralPath $vdf -Raw), '"path"\s+"([^"]+)"')) { $bibliotecas += $m.Groups[1].Value.Replace('\\', '\') }
    }
  }
  foreach ($d in Get-PSDrive -PSProvider FileSystem) {
    $bibliotecas += (Join-Path $d.Root 'SteamLibrary'), (Join-Path $d.Root 'Steam'), (Join-Path $d.Root 'Program Files (x86)/Steam')
  }
  foreach ($b in $bibliotecas | Where-Object { $_ } | Select-Object -Unique) {
    $r = [IO.Path]::Combine($b, 'steamapps', 'common', 'assettocorsa')   # tolera discos desconectados
    if (EsJuego $r) { return $r }
  }
  $r = (Read-Host 'No encontré Assetto Corsa. Pega la ruta de la carpeta assettocorsa').Trim('"', ' ')
  if (EsJuego $r) { return $r }
  throw 'Esa carpeta no es la de Assetto Corsa.'
}

function VersionCSP($ac) {
  $f = Join-Path $ac 'extension/config/data_manifest.ini'
  if (-not (Test-Path -LiteralPath $f)) { return 'no encontrada' }
  $l = Get-Content -LiteralPath $f | Where-Object { $_ -match '^\s*(SHADERS_PATCH|SHADERS_PATCH_BUILD)\s*=' }
  if ($l) { return ($l -join ' ').Trim() } else { return 'desconocida' }
}

# Bytes del surfaces.ini del usuario con el permiso para que la app controle la IA.
# Se edita su propio archivo: el mod no distribuye el de la pista.
function SurfacesConPermiso($f) {
  $lat = [Text.Encoding]::GetEncoding(28591)              # conserva cada byte tal como está
  $t = $lat.GetString([IO.File]::ReadAllBytes($f))
  $nl = "`n"; if ($t.Contains("`r`n")) { $nl = "`r`n" }
  $lineas = New-Object System.Collections.Generic.List[string]
  foreach ($l in ($t -split "`r?`n")) { $lineas.Add($l) }
  foreach ($c in @(@('SURFACE_0', 'WAV_PITCH', 'extended-0'), @('_SCRIPTING_PHYSICS', 'ALLOW_APPS', '1'))) {
    $ini = -1
    for ($i = 0; $i -lt $lineas.Count; $i++) { if ($lineas[$i] -match ('^\s*\[' + $c[0] + '\]')) { $ini = $i; break } }
    if ($ini -lt 0) {
      if ($c[0] -eq 'SURFACE_0') { throw 'El surfaces.ini de la pista no tiene la sección SURFACE_0.' }
      while ($lineas.Count -and -not $lineas[$lineas.Count - 1].Trim()) { $lineas.RemoveAt($lineas.Count - 1) }
      $lineas.Add(''); $lineas.Add("[$($c[0])]"); $lineas.Add("$($c[1])=$($c[2])"); $lineas.Add('')
      continue
    }
    $hecho = $false
    for ($i = $ini + 1; $i -lt $lineas.Count -and $lineas[$i] -notmatch '^\s*\['; $i++) {
      if ($lineas[$i] -match ('^\s*' + $c[1] + '\s*=')) { $lineas[$i] = "$($c[1])=$($c[2])"; $hecho = $true; break }
    }
    if (-not $hecho) { $lineas.Insert($ini + 1, "$($c[1])=$($c[2])") }
  }
  return ,$lat.GetBytes($lineas -join $nl)
}

function Instalar($ac, $pista) {
  foreach ($a in $archivos) {
    if (-not (Test-Path -LiteralPath (Join-Path $pista $a))) { throw "Falta $a de la pista asa26 en el juego. Instala la pista primero." }
  }
  $previo = @{}
  $estado = Join-Path $pista 'ia-asa-estado.txt'
  if (Test-Path -LiteralPath $estado) { foreach ($l in Get-Content -LiteralPath $estado) { $a, $h = $l -split '\|'; $previo[$a] = $h } }
  # Primero se calcula todo: si algo falla, no queda nada a medias
  $contenido = @{
    'ai/fast_lane.ai'   = [IO.File]::ReadAllBytes((Join-Path $raiz 'src/pista/ai/fast_lane.ai'))
    'data/surfaces.ini' = SurfacesConPermiso (Join-Path $pista 'data/surfaces.ini')
  }
  $sha = [Security.Cryptography.SHA256]::Create()
  $nuevo = @()
  foreach ($a in $archivos) {
    $dst = Join-Path $pista $a; $bak = "$dst.original"
    $h = Huella $dst
    $hn = [BitConverter]::ToString($sha.ComputeHash([byte[]]$contenido[$a])).Replace('-', '')
    if ($h -ne $hn) {
      # Solo se respalda un archivo que no haya puesto este instalador
      if ($h -ne $previo[$a]) {
        if ((Test-Path -LiteralPath $bak) -and (Huella $bak) -ne $h) { Move-Item -LiteralPath $bak "$bak.$(Get-Date -Format yyyyMMdd-HHmmss)" }
        Copy-Item -LiteralPath $dst $bak -Force
        Write-Host "  Respaldado: $a"
      }
      [IO.File]::WriteAllBytes($dst, [byte[]]$contenido[$a])
    }
    $nuevo += "$a|$hn"
  }
  Set-Content -LiteralPath $estado $nuevo -Encoding ASCII
  $lua = Join-Path $ac 'apps/lua'
  if (-not (Test-Path -LiteralPath $lua)) { New-Item -ItemType Directory -Path $lua | Out-Null }
  $destino = Join-Path $lua $app
  if (Test-Path -LiteralPath $destino) { Remove-Item -LiteralPath $destino -Recurse -Force }
  Copy-Item -LiteralPath (Join-Path $raiz "src/app/$app") $destino -Recurse
  Write-Host '  App y parche de pista copiados.'
  if ((VersionCSP $ac) -eq 'no encontrada') { Write-Host '  OJO: no veo Custom Shaders Patch instalado.' -ForegroundColor Yellow }
}

function Desinstalar($ac, $pista) {
  foreach ($a in $archivos) {
    $dst = Join-Path $pista $a; $bak = "$dst.original"
    if (Test-Path -LiteralPath $bak) { Move-Item -LiteralPath $bak $dst -Force; Write-Host "  Restaurado: $a" }
    else { Write-Host "  Sin respaldo, no toco: $a" -ForegroundColor Yellow }
  }
  $estado = Join-Path $pista 'ia-asa-estado.txt'
  if (Test-Path -LiteralPath $estado) { Remove-Item -LiteralPath $estado }
  $destino = Join-Path $ac "apps/lua/$app"
  if (Test-Path -LiteralPath $destino) { Remove-Item -LiteralPath $destino -Recurse -Force; Write-Host '  App eliminada.' }
}

function Informe($ac) {
  $dir = $Logs
  if (-not $dir) { $dir = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Assetto Corsa/logs' }
  if (-not (Test-Path -LiteralPath $dir)) { throw "No encuentro los registros del juego en $dir" }
  $sale = @("Informe del $(Get-Date -Format 'yyyy-MM-dd HH:mm')", "CSP: $(VersionCSP $ac)", '')
  $n = 0
  foreach ($f in Get-ChildItem -LiteralPath $dir -File | Where-Object { $_.Extension -in '.log', '.txt' } | Sort-Object LastWriteTime) {
    # Solo líneas de este mod: nada más del registro sale de ahí
    $l = @(Select-String -LiteralPath $f.FullName -Pattern 'IA ASA', $app -SimpleMatch | Select-Object -Last 400 | ForEach-Object { $_.Line })
    if ($l.Count) { $sale += "== $($f.Name) ($($f.LastWriteTime.ToString('yyyy-MM-dd HH:mm')))"; $sale += $l; $n += $l.Count }
  }
  if (-not $n) { $sale += 'Sin líneas del mod: la app no se abrió o no alcanzó a registrar nada.' }
  $dst = Join-Path $raiz 'stages/03_prueba-en-juego/output/ultimo-informe.txt'
  Set-Content -LiteralPath $dst $sale -Encoding UTF8
  Write-Host "  $n líneas guardadas en stages\03_prueba-en-juego\output\ultimo-informe.txt"
}

try {
  Write-Host "`nIA ASA Clase 1 - $Accion`n"
  $ac = BuscarJuego
  Set-Content -LiteralPath $memoria $ac -Encoding UTF8
  Write-Host "  Juego: $ac"
  if ($Accion -ne 'informe' -and (Get-Process -Name acs -ErrorAction SilentlyContinue)) { throw 'Assetto Corsa está abierto. Ciérralo y vuelve a intentar.' }
  $pista = Join-Path $ac 'content/tracks/asa26'
  switch ($Accion) { 'instalar' { Instalar $ac $pista } 'desinstalar' { Desinstalar $ac $pista } 'informe' { Informe $ac } }
  Write-Host "`nListo.`n" -ForegroundColor Green
} catch { Write-Host "`nNo se pudo: $($_.Exception.Message)`n" -ForegroundColor Red; exit 1 }
