local cerebro = require('nucleo/decision')
local tecnica = require('nucleo/tecnica')
local ritmo = require('nucleo/ritmo')
local telemetria = require('nucleo/telemetria')
local respeto = require('nucleo/respeto')
local curvas = require('datos/curvas')
local fabrica = require('datos/ritmos')
local pilotos = require('datos/pilotos')
local perfiles = require('datos/perfiles')

local LARGO = curvas.largo
local activo, avisos, autos, reloj = true, {}, {}, 0
local pie, ensayos = false, false
local mejorTraza = {}
local avanzada = false
local vueltasTotales = 99
local prueba = { auto = 1, lat = 0, encendida = false, guion = nil, resultado = '' }
local vueltas = {}
local escuelas, relojGuardar = {}, 0
local medidores = {}
local rastros = {}
local puedeFrenar = true

local function avisar(clave, txt) if not avisos[clave] then avisos[clave] = txt; ac.log('[IA ASA] ' .. txt) end end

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

local esPista = (function()
  local ok, id = pcall(function() return ac.getTrackID() end)
  return not ok or id == 'asa26'
end)()

local function curvaSiguiente(pos)
  for i, c in ipairs(curvas) do if pos <= c.fin then return c, i end end
  return curvas[1], 1
end
local function lateral(car)
  local ok, v = pcall(function() return ac.worldCoordinateToTrack(car.position).x end)
  return ok and v or 0
end
local function ladosPista(pos)
  local ok, v = pcall(function() return ac.getTrackAISplineSides(pos) end)
  if not ok or not v then avisar('lados', 'No se pudo leer el ancho de la pista'); return { izq = 3.5, der = 3.5 } end
  return { izq = math.max(v.x, 0.3), der = math.max(v.y, 0.3) }
end
local function distancia(de, a) return ((a - de + 0.5) % 1 - 0.5) * LARGO end

pcall(function() ac.log('[IA ASA] app cargada, CSP ' .. tostring(ac.getPatchVersion())) end)

local function restaurar()
  for i in pairs(autos) do
    fis('setAISplineOffset', i, 0, false); fis('setAICaution', i, 1)
    fis('setAIBrakeHint', i, 1); fis('setAIThrottleLimit', i, 1); fis('setAITyresHint', i, 1)
    if autos[i].ensayo == 'direccion' then fis('setAISteerMultiplier', i, 1) end
    if autos[i].nivel then fis('setAILevel', i, autos[i].nivel) end
  end
  autos = {}
end

local almacen
local function guardado(modelo)
  local ok = pcall(function() almacen = almacen or ac.storage({ ritmo4 = '', version = '' }) end)
  if not ok or not almacen then avisar('storage', 'No se puede guardar lo aprendido'); return nil end
  if almacen.version ~= fabrica.version then almacen.ritmo4, almacen.version = '', fabrica.version end
  for m, txt in tostring(almacen.ritmo4):gmatch('([^:;]+):([^;]*);') do if m == modelo then return txt end end
end
local function escuelaDe(i)
  local ok, modelo = pcall(function() return ac.getCarID(i) end)
  modelo = ok and modelo or 'auto'
  if not escuelas[modelo] then escuelas[modelo] = ritmo.cargar(guardado(modelo), curvas, fabrica[modelo]) end
  return escuelas[modelo], modelo
end
local function guardarRitmo()
  local t = {}
  for modelo, e in pairs(escuelas) do
    t[#t + 1] = modelo .. ':' .. ritmo.guardar(e) .. ';'
    ac.log('[IA ASA] ritmo modelo=' .. modelo .. ' ' .. ritmo.texto(e))
  end
  if almacen and #t > 0 then pcall(function() almacen.ritmo4 = table.concat(t) end) end
end

local function deslizar(car)
  local ok, v = pcall(function() return (math.abs(car.wheels[0].slipAngle) + math.abs(car.wheels[1].slipAngle)) / 2 end)
  if not ok then avisar('desliz', 'No se puede leer el deslizamiento'); return 0 end
  return v
end

local function repartir(t)
  local suma, r = 0, {}
  for _, v in pairs(t) do suma = suma + v end
  for n, v in pairs(t) do r[#r + 1] = string.format('%s=%.0f', n, 100 * v / math.max(suma, 0.01)) end
  table.sort(r)
  return table.concat(r, ' ')
end

local function medir(sim, dt)
  for i = 0, leer(sim, 'carsCount', 0) - 1 do
    local c = ac.getCar(i)
    if c then
      local m = medidores[i]
      if not m then m = { tel = telemetria.nueva(), traza = telemetria.nuevaTraza(400), quieto = 0 }; medidores[i] = m end
      local kmh, pos = leer(c, 'speedKmh', 0), leer(c, 'splinePosition', 0)
      local lista = telemetria.paso(m.tel, curvas, pos, kmh, dt, kmh > 30 and deslizar(c) or 0)
      if lista then
        m.minimos = {}
        for n, d in ipairs(lista) do m.minimos[n] = d.min / 3.6 end
        if autos[i] then
          ac.log(string.format('[IA ASA] conducta auto=%d %s | %s', i, repartir(autos[i].estados), repartir(autos[i].notas) .. (autos[i].pies and string.format(' pie=%.1fs', autos[i].pies) or '') .. string.format(' respeto=%.1fs freno=%.1fs', autos[i].respetos or 0, autos[i].frenadas or 0)))
          autos[i].pies, autos[i].respetos, autos[i].frenadas = nil, nil, nil
          autos[i].estados, autos[i].notas = {}, {}
        end
        ac.log(string.format('[IA ASA] tramos auto=%d quien=%s n=%d %s', i, autos[i] and autos[i].p.nombre or (leer(c, 'isAIControlled', i > 0) and 'IA' or 'jugador'),
          m.tel.n, telemetria.texto(lista)))
      end
      local traza = telemetria.trazar(m.traza, pos, function()
        return { c.position.x, c.position.z, kmh, leer(c, 'gas', 0), leer(c, 'brake', 0), leer(c, 'steer', 0) }
      end)
      if traza then m.pendiente = traza end
      m.corrio = m.corrio or kmh > 40
      if autos[i] and m.corrio and kmh > 5 and (kmh < 22 or leer(c, 'wheelsOutside', 0) >= 3) then autos[i].cuidado = 60 end
      m.quieto = kmh < 8 and m.corrio and (vueltas[i] or 0) < vueltasTotales and m.quieto + dt or 0
      if m.quieto > 6 and not m.avisado and autos[i] and vueltas[i] then
        m.avisado = true
        ac.log(string.format('[IA ASA] detenido auto=%d curva=%s pos=%.3f estado=%s modo=%s', i, curvas[telemetria.zona(curvas, pos)].nombre, pos,
          autos[i].o and autos[i].o.estado or '-', autos[i].modo or '-'))
      elseif kmh > 40 then m.avisado = false end
    end
  end
end

local function leerTodos(sim)
  local l = {}
  for i = 0, leer(sim, 'carsCount', 0) - 1 do
    local c = ac.getCar(i)
    if c and leer(c, 'isConnected', true) and not leer(c, 'isInPitlane', false) and not leer(c, 'isInPit', false) then
      l[#l + 1] = { i = i, pos = leer(c, 'splinePosition', 0), v = math.max(leer(c, 'speedKmh', 0) / 3.6, 0.1),
        lat = lateral(c), lados = ladosPista(leer(c, 'splinePosition', 0)), vuelta = leer(c, 'lapCount', 0), ia = leer(c, 'isAIControlled', i > 0) }
    end
  end
  for _, c in ipairs(l) do c.latM = respeto.metros(c.lat, c.lados) end
  return l
end

local function seguirRastros(todos, dt)
  for _, c in ipairs(todos) do
    local r = rastros[c.i]
    if not r then
      r = { perfil = respeto.nuevoPerfil(c.ia and perfiles.ia or perfiles.jugador), v = c.v, lat = c.latM, a = 0, vLat = 0 }
      rastros[c.i] = r
    end
    local a, vLat = (c.v - r.v) / dt, (c.latM - r.lat) / dt
    if math.abs(a) > 25 or math.abs(vLat) > 12 then a, vLat = 0, 0 end
    r.a, r.vLat = 0.5 * r.a + 0.5 * a, 0.5 * r.vLat + 0.5 * vLat
    r.v, r.lat = c.v, c.latM
    respeto.observar(r.perfil, curvas, c.pos, c.v, c.latM)
    c.a, c.vLat, c.perfil = r.a, r.vLat, r.perfil
  end
end

local function situacion(yo, todos, c, sim, t)
  local s = { gapDel = 99, gapTras = 99, cierreDel = 0, cierreTras = 0, latDel = 0, latTras = 0, distDel = 999,
    idDel = -1, lat = yo.lat, ocupadoIzq = false, ocupadoDer = false, banderaAzul = false, tCarrera = t, vecinos = {} }
  for _, r in ipairs(todos) do
    if r.i ~= yo.i and not (r.v < 5 and math.abs(r.lat) > 1) then
      local d = distancia(yo.pos, r.pos)
      local dy = r.latM - yo.latM
      if d > -30 and d < 60 then s.vecinos[#s.vecinos + 1] = { d = d, lat = r.latM, v = r.v, a = r.a, vLat = r.vLat, pos = r.pos, perfil = r.perfil } end
      if math.abs(d) < 5.0 and math.abs(dy) > 1.1 then
        if dy < 0 then s.ocupadoIzq = true else s.ocupadoDer = true end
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

local toques, tiempoToques, ultimoToque = {}, 0, {}
local function vigilarToques(sim, dt)
  tiempoToques = tiempoToques + dt
  for i = 0, leer(sim, 'carsCount', 0) - 1 do
    local c = ac.getCar(i)
    local j = c and leer(c, 'collisionDepth', 0) > 0.005 and leer(c, 'collidedWith', 0) - 1 or -1
    local r = j >= 0 and j ~= i and ac.getCar(j)
    if r then
      local clave = math.min(i, j) * 100 + math.max(i, j)
      if tiempoToques - (toques[clave] or -9) > 2 then
        local d = distancia(c.splinePosition, r.splinePosition)
        local tras, del = i, j
        if d < 0 then tras, del = j, i end
        local ct, cd = ac.getCar(tras), ac.getCar(del)
        local lt, ld = lateral(ct), lateral(cd)
        local jugador = not leer(ct, 'isAIControlled', tras > 0) or not leer(cd, 'isAIControlled', del > 0)
        ac.log(string.format('[IA ASA] toque atras=%d adelante=%d jugador=%s curva=%s pos=%.3f d=%.1f lat=%.1f/%.1f v=%.0f/%.0f estado=%s/%s tipo=%s', tras, del,
          jugador and 'si' or 'no', curvas[telemetria.zona(curvas, ct.splinePosition)].nombre, ct.splinePosition, math.abs(d),
          respeto.metros(lt, ladosPista(ct.splinePosition)), respeto.metros(ld, ladosPista(cd.splinePosition)), ct.speedKmh, cd.speedKmh,
          autos[tras] and autos[tras].o and autos[tras].o.estado or '-', autos[del] and autos[del].o and autos[del].o.estado or '-', math.abs(d) < respeto.cfg.puerta and 'roce' or 'golpe'))
        ultimoToque[i], ultimoToque[j] = { t = tiempoToques, con = j }, { t = tiempoToques, con = i }
        if autos[tras] and math.abs(d) >= respeto.cfg.puerta then autos[tras].cuidado = math.max(autos[tras].cuidado or 0, 20) end
      end
      toques[clave] = tiempoToques
    end
    local u = ultimoToque[i]
    if u and c and tiempoToques - u.t < 5 and leer(c, 'speedKmh', 0) < 20 then
      ultimoToque[i] = nil
      ac.log(string.format('[IA ASA] trompo auto=%d con=%d curva=%s', i, u.con, curvas[telemetria.zona(curvas, c.splinePosition)].nombre))
    end
  end
end

local function anotarVueltas(todos)
  for _, c in ipairs(todos) do
    if vueltas[c.i] and c.vuelta > vueltas[c.i] then
      local ms = leer(ac.getCar(c.i), 'previousLapTimeMs', 0)
      local a = autos[c.i]
      ac.log(string.format('[IA ASA] vuelta auto=%d piloto=%s n=%d tiempo=%.3f activa=%s tecnica=%s', c.i,
        a and a.p.nombre or (c.ia and 'IA' or 'jugador'), c.vuelta, ms / 1000, tostring(activo), tostring(avanzada)))
      local r = rastros[c.i]
      if r and not c.ia then
        local t = {}
        for i, z in ipairs(curvas) do
          local f = r.perfil.curvas[i]
          if f then t[#t + 1] = string.format('%s=%.0f/%.0f', z.nombre, f.media, f.varia) end
        end
        ac.log(string.format('[IA ASA] frenada auto=%d %s', c.i, table.concat(t, ' ')))
      end
    end
    vueltas[c.i] = c.vuelta
    local m = medidores[c.i]
    if m and m.pendiente then
      local ms, quien = leer(ac.getCar(c.i), 'previousLapTimeMs', 0), c.ia and 'IA' or 'jugador'
      if ms > 0 and c.vuelta > 1 and ms < (mejorTraza[quien] or 1e9) then
        mejorTraza[quien] = ms
        for _, l in ipairs(telemetria.lineas(m.pendiente, 400, 20)) do
          ac.log(string.format('[IA ASA] traza quien=%s auto=%d t=%.3f %s', quien, c.i, ms / 1000, l))
        end
      end
      m.pendiente = nil
    end
  end
end

local function aplicarTecnica(i, a, dt)
  local ok, err = pcall(function()
    local car = ac.getCar(i)
    a.med = a.med or medidas(i)
    a.tec = a.tec or tecnica.nuevaMemoria()
    local look, vel, d = car.look, car.velocity, a.med
    local rumbo = math.atan2(look.x, look.z)
    local giro = a.rumbo and ((rumbo - a.rumbo + math.pi) % (2 * math.pi) - math.pi) / math.max(dt, .001) or 0
    a.rumbo, a.guinada = rumbo, (a.guinada or 0) + (giro - (a.guinada or 0)) * math.min(dt * 25, 1)
    local vx = math.max(vel.x * look.x + vel.z * look.z, 1)
    local vy = vel.x * look.z - vel.z * look.x
    if math.abs(vy / vx) < .05 and vx > 12 then
      a.signo = math.max(-50, math.min(50, (a.signo or 0) + car.steer * a.guinada * dt))
    end
    if math.abs(a.signo or 0) < 5 then return end

    local c, ic = curvaSiguiente(car.splinePosition)
    local dist = 6 + vx * .45
    local meta = ac.trackProgressToWorldCoordinate((car.splinePosition + dist / LARGO) % 1, false)
    local dx, dz = meta.x - car.position.x, meta.z - car.position.z
    local ang = math.atan2(dx * look.z - dz * look.x, dx * look.x + dz * look.z)
    local dir = math.atan(2 * d.ejes * math.sin(ang) / math.max(math.sqrt(dx * dx + dz * dz), 4))
    local o = tecnica.calcular({ v = vx, vVertice = medidores[i] and medidores[i].minimos and medidores[i].minimos[ic], distVertice = (c.vertice - car.splinePosition) * LARGO,
      ay = vx * a.guinada / 9.81, deslizTras = math.atan((vy - d.atras * a.guinada) / vx), guinada = a.guinada,
      guinadaEsperada = vx * dir / (d.ejes + .0025 * vx * vx), direccion = dir,
      curva = ic, freno = a.modo == 'TRAIL' and 0 or car.splinePosition >= c.frenada and car.brake or 0 }, a.p, a.tec, dt)
    a.modo = o.modo
    if o.modo == 'BASE' then return end
    local mando = ac.overrideCarControls(i)
    if o.volante then mando.steer = math.max(-1, math.min(1, o.volante / d.giro)) * (a.signo > 0 and 1 or -1) end
    if o.freno then mando.brake = o.freno end
    if o.gas then mando.gas = o.gas end
  end)
  if not ok then avanzada = false; avisar('tecnica', 'Técnica avanzada apagada: ' .. tostring(err)) end
end

local function aplicarPie(i, a, dt)
  local ok, err = pcall(function()
    local car = ac.getCar(i)
    local c, ic = curvaSiguiente(car.splinePosition)
    a.piem = a.piem or {}
    local o = tecnica.pieIzquierdo({ curva = ic, enCurva = car.splinePosition >= c.frenada and car.splinePosition <= c.fin,
      v = car.speedKmh / 3.6, freno = car.brake, gas = car.gas, desliz = deslizar(car) }, a.piem, dt)
    if not o or a.modoPropio then return end
    local mando = ac.overrideCarControls(i)
    mando.gas, mando.brake = o.gas, o.freno
    a.pies = (a.pies or 0) + dt
  end)
  if not ok then pie = false; avisar('pie', 'Pie izquierdo apagado: ' .. tostring(err)) end
end

local function frenarPorChoque(i, a, dt)
  if not a.o or a.o.frena ~= 1 then return end
  local ok, err = pcall(function()
    local car = ac.getCar(i)
    if car.speedKmh < 25 then return end
    local mando = ac.overrideCarControls(i)
    mando.gas, mando.brake = 0, math.max(car.brake, a.enCurva and 0.25 or 0.5)
    a.frenadas = (a.frenadas or 0) + dt
  end)
  if not ok then puedeFrenar = false; avisar('frenar', 'La IA no puede frenar por su cuenta: ' .. tostring(err)) end
end

local function aprender(a, yo, s, ic, dt)
  local g = ritmo.grupo(curvas, ic)
  if a.zona ~= g then a.zona, a.agarre = g, a.escuela[g].agarre end
  a.estados[a.mem.estado] = (a.estados[a.mem.estado] or 0) + dt
  a.cuidado = math.max((a.cuidado or 0) - dt, 0)
  local z = ritmo.zonaDeNota(curvas, yo.pos)
  if a.nota ~= z then
    if a.pasada then
      local r = ritmo.cerrar(a.escuela[a.nota], a.pasada, a.completa)
      a.notas[r] = (a.notas[r] or 0) + 1
    end
    a.completa = a.nota ~= nil
    a.nota, a.pasada = z, ritmo.nuevaPasada(a.agarre)
  end
  local libre = a.mem.estado == 'RITMO' and s.gapDel > 0.8 and not a.o.respeta and a.cuidado == 0 and not a.modoPropio and not a.ensayo and not pie
  ritmo.muestra(a.pasada, dt, libre, leer(ac.getCar(yo.i), 'wheelsOutside', 0) >= 3)
end

local function ensayar(i, a)
  if not ensayos or a.ensayo then return end
  if i == 5 then a.ensayo = 'direccion'; fis('setAISteerMultiplier', i, 0.8)
  elseif i == 6 then a.ensayo = 'mirada'; fis('setAILookaheadBase', i, 25) end
  if a.ensayo then ac.log(string.format('[IA ASA] ensayo auto=%d tipo=%s', i, a.ensayo)) end
end

function script.update(dt)
  local sim = ac.getSim()
  if not esPista then return end
  medir(sim, dt)
  vigilarToques(sim, dt)
  if activo and pie and permitido() then
    for i, a in pairs(autos) do aplicarPie(i, a, dt) end
  end
  if activo and avanzada and permitido() then
    for i, a in pairs(autos) do aplicarTecnica(i, a, dt) end
  end
  if activo and puedeFrenar and not prueba.encendida and not prueba.guion and permitido() then
    for i, a in pairs(autos) do frenarPorChoque(i, a, dt) end
  end
  reloj = reloj + dt
  if reloj < 0.1 then return end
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
  relojGuardar = relojGuardar + paso
  if relojGuardar > 30 then relojGuardar = 0; guardarRitmo() end
  local todos = leerTodos(sim)
  seguirRastros(todos, paso)
  local presentes = {}
  for _, yo in ipairs(todos) do
    presentes[yo.i] = true
    if yo.ia then
      local a = autos[yo.i]
      if not a then
        a = { mem = cerebro.nuevaMemoria(yo.i + 1), p = pilotos[yo.i % #pilotos + 1], lat = yo.lat, carril = yo.lat, plan = {}, estados = {}, notas = {} }
        autos[yo.i] = a
        local modelo
        a.escuela, modelo = escuelaDe(yo.i)
        a.nivel = leer(ac.getCar(yo.i), 'aiLevel', 1)
        fis('setAILevel', yo.i, 1)
        ac.log(string.format('[IA ASA] piloto auto=%d modelo=%s nombre=%s nivel_original=%.2f', yo.i, modelo, a.p.nombre, a.nivel))
      end
      local c, ic = curvaSiguiente(yo.pos)
      local s = situacion(yo, todos, c, sim, t)
      s.carrilLargada = math.max(-0.7, math.min(0.7, a.carril))
      local o = cerebro.decidir(s, a.p, a.mem, c, ic, paso)
      respeto.aplicar(o, { lat = yo.latM, v = yo.v, pos = yo.pos, perfil = yo.perfil, largada = t < cerebro.cfg.tLargada }, s.vecinos, yo.lados, curvas, a.plan)
      a.enCurva = s.enCurva
      if o.libera and not a.trabado then ac.log(string.format('[IA ASA] suelta auto=%d pos=%.3f', yo.i, yo.pos)) end
      a.trabado = o.libera
      if o.libera then a.lat = yo.lat end
      if o.respeta then a.respetos = (a.respetos or 0) + paso end
      local maxPaso = 0.9 * paso
      a.lat = a.lat + math.max(-maxPaso, math.min(maxPaso, o.lat - a.lat))
      a.o, a.gap = o, s.gapDel
      a.modoPropio = avanzada and a.modo and a.modo ~= 'BASE'
      aprender(a, yo, s, ic, paso)
      fis('setAISplineOffset', yo.i, o.libera and 0 or a.lat, not o.libera)
      fis('setAICaution', yo.i, o.cautela)
      ensayar(yo.i, a)
      local cuida = a.cuidado > 0 and 0.94 or 1
      fis('setAIBrakeHint', yo.i, o.freno * a.escuela[a.zona].freno * (cuida < 1 and 0.97 or 1))
      fis('setAITyresHint', yo.i, a.agarre * cuida * (0.7 + 0.3 * a.p.ritmo))
      fis('setAIThrottleLimit', yo.i, o.gas)
    end
  end
  for i, a in pairs(autos) do if not presentes[i] and a.o then a.o.frena = 0 end end
end

function script.windowMain()
  if not esPista then ui.textWrapped('Esta app es solo para la pista asa26.'); return end
  if not permitido() then
    ui.textWrapped('La pista no autoriza el control físico. Instala el parche de asa26 (surfaces.ini) y reinicia la sesión.')
  end
  if ui.checkbox('IA activa', activo) then activo = not activo; if not activo then guardarRitmo(); restaurar() end end
  if ui.button('Prueba guiada (auto 1)') then prueba.guion = { t = 0, suma = { 0, 0 }, n = { 0, 0 } } end
  if prueba.resultado ~= '' then ui.textWrapped(prueba.resultado) end
  if ui.checkbox('Prueba lateral manual (auto 1)', prueba.encendida) then prueba.encendida = not prueba.encendida end
  if prueba.encendida then prueba.lat = ui.slider('##lat', prueba.lat, -1, 1, 'Lateral: %.2f') end
  if ui.checkbox('Trail braking y contravolante (experimental)', avanzada) then avanzada = not avanzada end
  if ui.checkbox('Pie izquierdo: freno y gas a la vez (experimental)', pie) then pie = not pie end
  if ui.checkbox('Ensayos de dirección, autos 5 y 6 (experimental)', ensayos) then ensayos = not ensayos end
  if ui.button('Volver al ritmo de fábrica') then
    escuelas = {}
    if almacen then almacen.ritmo4 = '' end
    restaurar()
  end
  for modelo, e in pairs(escuelas) do
    local suma, n = 0, 0
    for _, z in ipairs(e) do suma, n = suma + z.agarre, n + z.pasadas end
    ui.text(string.format('Ritmo %s: agarre x%.2f, %d curvas aprendidas', modelo, suma / #e, n))
  end
  ui.separator()
  for i, a in pairs(autos) do
    if type(a) == 'table' and a.o then
      ui.text(string.format('%2d  %-10s %-9s lat %+.2f  dif %.1fs  %s', i, a.p.nombre, a.o.estado, a.lat, math.min(a.gap, 99), avanzada and a.modo or ''))
    end
  end
  for _, txt in pairs(avisos) do ui.textWrapped('! ' .. txt) end
end
