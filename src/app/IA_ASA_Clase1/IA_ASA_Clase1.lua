-- SPDX-License-Identifier: GPL-3.0-only
-- Puente entre Assetto Corsa (CSP) y el núcleo de decisiones.
-- SIN PROBAR EN EL JUEGO: los nombres de campos se confirman en la etapa 03.
local cerebro = require('nucleo/decision')
local tecnica = require('nucleo/tecnica')
local curvas = require('datos/curvas')
local pilotos = require('datos/pilotos')

local LARGO = curvas.largo
local activo, avisos, autos, reloj = false, {}, {}, 0
local avanzada = false                                    -- trail braking y contravolante (experimental)
local vueltasTotales = 99
local prueba = { auto = 1, lat = 0, encendida = false, guion = nil, resultado = '' }
local vueltas = {}

local function avisar(clave, txt) if not avisos[clave] then avisos[clave] = txt; ac.log('[IA ASA] ' .. txt) end end

-- Llamadas y lecturas protegidas: si algo no existe en esta versión de CSP, se informa y no se cae.
local function fis(nombre, ...)
  local ok, err = pcall(function(...) return physics[nombre](...) end, ...)
  if not ok then avisar(nombre, 'physics.' .. nombre .. ' falló: ' .. tostring(err)) end
end
local function leer(obj, campo, defecto)
  local ok, v = pcall(function() return obj[campo] end)
  if ok and v ~= nil then return v end
  avisar('campo_' .. campo, 'Campo no disponible: ' .. campo)
  return defecto
end
local function permitido()
  local ok, v = pcall(function() return physics.allowed() end)
  return ok and v
end

local function curvaSiguiente(pos)
  for i, c in ipairs(curvas) do if pos <= c.fin then return c, i end end
  return curvas[1], 1
end
local function lateral(car)
  local ok, v = pcall(function() return ac.worldCoordinateToTrack(car.position).x end)
  return ok and v or 0
end
local function distancia(de, a) return ((a - de + 0.5) % 1 - 0.5) * LARGO end   -- + si 'a' va adelante

pcall(function() ac.log('[IA ASA] app cargada, CSP ' .. tostring(ac.getPatchVersion())) end)

local function restaurar()
  for i in pairs(autos) do
    fis('setAISplineOffset', i, 0, false); fis('setAICaution', i, 1)
    fis('setAIBrakeHint', i, 1); fis('setAIThrottleLimit', i, 1)
  end
  autos = {}
end

local function leerTodos(sim)
  local l = {}
  for i = 0, leer(sim, 'carsCount', 0) - 1 do
    local c = ac.getCar(i)
    if c and leer(c, 'isConnected', true) and not leer(c, 'isInPitlane', false) then
      l[#l + 1] = { i = i, pos = leer(c, 'splinePosition', 0), v = math.max(leer(c, 'speedKmh', 0) / 3.6, 0.1),
        lat = lateral(c), vuelta = leer(c, 'lapCount', 0), ia = leer(c, 'isAIControlled', i > 0) }
    end
  end
  return l
end

local function situacion(yo, todos, c, sim, t)
  local s = { gapDel = 99, gapTras = 99, cierreDel = 0, cierreTras = 0, latDel = 0, latTras = 0, distDel = 999,
    idDel = -1, lat = yo.lat, ocupadoIzq = false, ocupadoDer = false, banderaAzul = false, tCarrera = t }
  for _, r in ipairs(todos) do
    if r.i ~= yo.i then
      local d = distancia(yo.pos, r.pos)
      if math.abs(d) < 5.0 and math.abs(r.lat - yo.lat) > 0.3 then   -- al lado, no detrás
        if r.lat < yo.lat then s.ocupadoIzq = true else s.ocupadoDer = true end
      end
      if d > 0 and d < s.distDel then
        s.distDel, s.gapDel, s.idDel = d, math.max(d - 4, 0) / yo.v, r.i
        s.cierreDel, s.latDel = yo.v - r.v, r.lat
      elseif d < 0 and math.max(-d - 4, 0) / r.v < s.gapTras then
        s.gapTras, s.cierreTras, s.latTras = math.max(-d - 4, 0) / r.v, r.v - yo.v, r.lat
        s.banderaAzul = r.vuelta > yo.vuelta and s.gapTras < 0.8
      end
    end
  end
  s.enCurva = yo.pos >= c.frenada and yo.pos <= c.fin
  s.tFrenada = ((c.frenada - yo.pos) % 1) * LARGO / yo.v
  if s.enCurva then s.tFrenada = 0 end
  s.vueltasRestantes = math.max(vueltasTotales - yo.vuelta, 0)
  return s
end

-- Datos del auto necesarios para pasar de ángulo de rueda a volante
local function medidas(i)
  local d = { ejes = 2.45, atras = 1.45, giro = 0.55 }
  local ok = pcall(function()
    local car, sus = ac.INIConfig.carData(i, 'car.ini'), ac.INIConfig.carData(i, 'suspensions.ini')
    d.ejes = sus:get('BASIC', 'WHEELBASE', 2.45)
    d.atras = d.ejes * sus:get('BASIC', 'CG_LOCATION', 0.59)
    d.giro = math.rad(car:get('CONTROLS', 'STEER_LOCK', 450) / car:get('CONTROLS', 'STEER_RATIO', 14))
  end)
  if not ok then avisar('medidas', 'No se leyeron los datos del auto; uso valores típicos') end
  return d
end

-- Prueba guiada: 8 s a la izquierda, 8 s a la derecha y veredicto en el registro
local function guion(paso)
  local g = prueba.guion
  local car = ac.getCar(prueba.auto)
  if not car then prueba.resultado, prueba.guion = 'No hay rival (auto 1)', nil; return end
  if car.speedKmh < 40 then prueba.resultado = 'Esperando a que el rival pase los 40 km/h'; return end
  g.t = g.t + paso
  local fase = g.t < 8 and 1 or 2
  fis('setAISplineOffset', prueba.auto, fase == 1 and -0.6 or 0.6, true)
  if g.t % 8 > 4 then g.suma[fase] = g.suma[fase] + lateral(car); g.n[fase] = g.n[fase] + 1 end
  prueba.resultado = string.format('Probando lado %s...', fase == 1 and 'izquierdo' or 'derecho')
  if g.t >= 16 then
    local iz, de = g.suma[1] / math.max(g.n[1], 1), g.suma[2] / math.max(g.n[2], 1)
    prueba.resultado = string.format('%s (orden -0.6: %.2f, orden +0.6: %.2f)',
      de - iz > 0.3 and 'FUNCIONA' or iz - de > 0.3 and 'AL REVÉS' or 'NO OBEDECE', iz, de)
    ac.log('[IA ASA] prueba lateral: ' .. prueba.resultado)
    fis('setAISplineOffset', prueba.auto, 0, false)
    prueba.guion = nil
  end
end

-- Anota cada vuelta para compararla con el tiempo de referencia real
local function anotarVueltas(todos)
  for _, c in ipairs(todos) do
    if vueltas[c.i] and c.vuelta > vueltas[c.i] then
      local ms = leer(ac.getCar(c.i), 'previousLapTimeMs', 0)
      local a = autos[c.i]
      ac.log(string.format('[IA ASA] vuelta auto=%d piloto=%s n=%d tiempo=%.3f activa=%s tecnica=%s', c.i,
        a and a.p.nombre or (c.ia and 'IA' or 'jugador'), c.vuelta, ms / 1000, tostring(activo), tostring(avanzada)))
    end
    vueltas[c.i] = c.vuelta
  end
end

-- Corre en cada cuadro: el contravolante no puede esperar 0,1 s
local function aplicarTecnica(i, a, dt)
  local ok, err = pcall(function()
    local car = ac.getCar(i)
    a.med = a.med or medidas(i)
    a.tec = a.tec or tecnica.nuevaMemoria()
    local look, vel, d = car.look, car.velocity, a.med
    local rumbo = math.atan2(look.x, look.z)              -- crece hacia la izquierda
    local giro = a.rumbo and ((rumbo - a.rumbo + math.pi) % (2 * math.pi) - math.pi) / math.max(dt, .001) or 0
    a.rumbo, a.guinada = rumbo, (a.guinada or 0) + (giro - (a.guinada or 0)) * math.min(dt * 25, 1)
    local vx = math.max(vel.x * look.x + vel.z * look.z, 1)
    local vy = vel.x * look.z - vel.z * look.x            -- positivo hacia la izquierda
    if math.abs(vy / vx) < .05 and vx > 12 then           -- aprende hacia qué lado gira el volante del juego
      a.signo = math.max(-50, math.min(50, (a.signo or 0) + car.steer * a.guinada * dt))
    end
    if math.abs(a.signo or 0) < 5 then return end         -- todavía no hay evidencia suficiente

    local c = curvaSiguiente(car.splinePosition)
    local dist = 6 + vx * .45
    local meta = ac.trackProgressToWorldCoordinate((car.splinePosition + dist / LARGO) % 1, false)
    local dx, dz = meta.x - car.position.x, meta.z - car.position.z
    local ang = math.atan2(dx * look.z - dz * look.x, dx * look.x + dz * look.z)
    local dir = math.atan(2 * d.ejes * math.sin(ang) / math.max(math.sqrt(dx * dx + dz * dz), 4))
    local o = tecnica.calcular({ v = vx, vVertice = c.vVertice / 3.6, distVertice = (c.vertice - car.splinePosition) * LARGO,
      ay = vx * a.guinada / 9.81, deslizTras = math.atan((vy - d.atras * a.guinada) / vx), guinada = a.guinada,
      guinadaEsperada = vx * dir / (d.ejes + .0025 * vx * vx), direccion = dir,
      frenando = car.splinePosition >= c.frenada and car.brake > .02 }, a.p, a.tec, dt)
    a.modo = o.modo
    if o.modo == 'BASE' then return end                   -- sin orden propia: manda la IA del juego
    local mando = ac.overrideCarControls(i)
    if o.volante then mando.steer = math.max(-1, math.min(1, o.volante / d.giro)) * (a.signo > 0 and 1 or -1) end
    if o.freno then mando.brake = o.freno end
    if o.gas then mando.gas = o.gas end
  end)
  if not ok then avanzada = false; avisar('tecnica', 'Técnica avanzada apagada: ' .. tostring(err)) end
end

function script.update(dt)
  local sim = ac.getSim()
  if activo and avanzada and permitido() then
    for i, a in pairs(autos) do aplicarTecnica(i, a, dt) end
  end
  reloj = reloj + dt
  if reloj < 0.1 then return end                          -- decide 10 veces por segundo
  local paso = reloj; reloj = 0
  anotarVueltas(leerTodos(sim))
  if not permitido() then return end
  if prueba.guion then guion(paso); return end

  if prueba.encendida then
    fis('setAISplineOffset', prueba.auto, prueba.lat, true); return
  end
  if not activo then return end
  local t = -leer(sim, 'timeToSessionStart', -99999) / 1000
  if t < 0 then return end
  local okV, v = pcall(function() return ac.getSession(sim.currentSessionIndex).laps end)
  if okV and v and v > 0 then vueltasTotales = v
  elseif not okV then avisar('vueltas', 'No se pudo leer el total de vueltas') end
  local todos = leerTodos(sim)
  for _, yo in ipairs(todos) do
    if yo.ia then
      local a = autos[yo.i]
      if not a then
        a = { mem = cerebro.nuevaMemoria(yo.i + 1), p = pilotos[yo.i % #pilotos + 1], lat = yo.lat, carril = yo.lat }
        autos[yo.i] = a
      end
      local c, ic = curvaSiguiente(yo.pos)
      local s = situacion(yo, todos, c, sim, t)
      s.carrilLargada = math.max(-0.7, math.min(0.7, a.carril))
      local o = cerebro.decidir(s, a.p, a.mem, c, ic, paso)
      local maxPaso = 0.9 * paso                          -- movimiento lateral suave
      a.lat = a.lat + math.max(-maxPaso, math.min(maxPaso, o.lat - a.lat))
      a.o, a.gap = o, s.gapDel
      fis('setAISplineOffset', yo.i, a.lat, true)
      fis('setAICaution', yo.i, o.cautela)
      fis('setAIBrakeHint', yo.i, o.freno)
      fis('setAIThrottleLimit', yo.i, o.gas)
    end
  end
end

function script.windowMain()
  if not permitido() then
    ui.textWrapped('La pista no autoriza el control físico. Instala el parche de asa26 (surfaces.ini) y reinicia la sesión.')
  end
  if ui.checkbox('IA activa', activo) then activo = not activo; if not activo then restaurar() end end
  if ui.button('Prueba guiada (auto 1)') then prueba.guion = { t = 0, suma = { 0, 0 }, n = { 0, 0 } } end
  if prueba.resultado ~= '' then ui.textWrapped(prueba.resultado) end
  if ui.checkbox('Prueba lateral manual (auto 1)', prueba.encendida) then prueba.encendida = not prueba.encendida end
  if prueba.encendida then prueba.lat = ui.slider('##lat', prueba.lat, -1, 1, 'Lateral: %.2f') end
  if ui.checkbox('Trail braking y contravolante (experimental)', avanzada) then avanzada = not avanzada end
  ui.separator()
  for i, a in pairs(autos) do
    if type(a) == 'table' and a.o then
      ui.text(string.format('%2d  %-10s %-9s lat %+.2f  dif %.1fs  %s', i, a.p.nombre, a.o.estado, a.lat, math.min(a.gap, 99), avanzada and a.modo or ''))
    end
  end
  for _, txt in pairs(avisos) do ui.textWrapped('! ' .. txt) end
end
