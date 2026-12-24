local M, curvas, pilotos, sim, ritmo, tel, tecnica = ...
local n = 0
local function base(x)
  local s = { gapDel = 99, gapTras = 99, cierreDel = 0, cierreTras = 0, latDel = 0, latTras = 0, lat = 0, distDel = 999, idDel = -1,
    ocupadoIzq = false, ocupadoDer = false, tFrenada = 5, enCurva = false, vueltasRestantes = 10, tCarrera = 60, banderaAzul = false, carrilLargada = 0.3 }
  for k, v in pairs(x or {}) do s[k] = v end
  return s
end
local function es(txt, x, p, ic, esperado, m)
  m = m or M.nuevaMemoria(3); m.t = 5
  local o = M.decidir(base(x), p, m, curvas[ic], ic, 0.1)
  assert(o.estado == esperado, txt .. ': esperaba ' .. esperado .. ' y dio ' .. o.estado); n = n + 1
  return o, m
end
local caz, est, mur = pilotos[1], pilotos[2], pilotos[3]
es('solo', {}, est, 3, 'RITMO')
es('largada', { tCarrera = 3 }, est, 1, 'LARGADA')
es('largada en paralelo', { tCarrera = 3, ocupadoIzq = true }, est, 1, 'LARGADA')
es('impacto', { gapDel = .2, distDel = 6, cierreDel = 9, idDel = 4 }, caz, 7, 'EVITAR')
local cerca = { gapDel = .25, distDel = 14, cierreDel = 2, idDel = 4, tFrenada = 1.5 }
local o, m = es('ataque en C3', cerca, caz, 3, 'ATACAR')
assert(o.lat < 0, 'C3 es izquierda: el interior es negativo'); n = n + 1
es('sin ataque en C7', cerca, caz, 7, 'SEGUIR')
es('rebufo', { gapDel = .5, distDel = 25, cierreDel = 1, idDel = 4, tFrenada = 6, latDel = .3 }, est, 3, 'REBUFO')
es('defensa', { gapTras = .4, cierreTras = 2, tFrenada = 2 }, mur, 3, 'DEFENDER')
es('bandera azul', { banderaAzul = true }, caz, 3, 'CEDER')
o = es('paralelo', { ocupadoIzq = true }, est, 7, 'PARALELO')
assert(o.lat > 0, 'debe dejar espacio a la izquierda'); n = n + 1
m.t = 1; o = M.decidir(base{ idDel = 9 }, caz, m, curvas[3], 3, .1)
assert(o.estado == 'RITMO', 'tras pasar vuelve al ritmo'); n = n + 1

math.randomseed(7)
local cambios, pasos, visto = 0, 0, {}
for piloto = 1, #pilotos do
  local mem, prev = M.nuevaMemoria(piloto), nil
  local s, ic = base(), 1
  for i = 1, 40000 do
    if i % 40 == 1 then ic = ic % #curvas + 1 end
    s.gapDel = math.max(.02, math.min(4, s.gapDel > 5 and 2 or s.gapDel + (math.random() - .5) * .12)); s.distDel = s.gapDel * 30 + 4
    s.gapTras = math.max(.02, math.min(4, s.gapTras > 5 and 2 or s.gapTras + (math.random() - .5) * .12))
    s.cierreDel = math.max(-5, math.min(7, s.cierreDel + (math.random() - .5))); s.cierreTras = -s.cierreDel
    s.latDel = math.max(-1, math.min(1, s.latDel + (math.random() - .5) * .1)); s.idDel = 1 + math.floor(i / 300) % 5
    s.tFrenada = 4 - (i % 40) / 10; s.enCurva = i % 40 > 34
    s.ocupadoIzq = i % 211 < 12; s.ocupadoDer = i % 307 < 12; s.vueltasRestantes = 20 - math.floor(i / 2000)
    s.lat = math.random() * 1.4 - .7
    local r = M.decidir(s, pilotos[piloto], mem, curvas[ic], ic, .1)
    assert(r.lat >= -1 and r.lat <= 1 and r.freno > .7 and r.freno < 1.15, 'orden fuera de rango')
    if r.estado == 'ATACAR' or r.estado == 'DEFENDER' then
      assert(not (r.lat < 0 and s.ocupadoIzq) and not (r.lat > 0 and s.ocupadoDer), r.estado .. ' hacia un auto')
    end
    if prev and prev ~= r.estado then cambios = cambios + 1 end
    prev, pasos, visto[r.estado] = r.estado, pasos + 1, (visto[r.estado] or 0) + 1
  end
end
local porSeg = cambios / (pasos * .1)
assert(porSeg < 1, 'demasiados cambios de estado: ' .. porSeg)
local function mejor(trail)
  local t0, s1 = 99, 0
  for s0 = 60, 100, 2 do
    local t, err, vmin = sim.entrada(trail, s0)
    if err < 1 and vmin > 45 and t < t0 then t0, s1 = t, s0 end
  end
  return t0, s1
end
local tSin, sSin = mejor(false); local tCon, sCon = mejor(true)
assert(tCon < tSin and sCon > sSin, 'el trail braking debe frenar más tarde y ganar tiempo'); n = n + 1
local salvados, perdidos = 0, 0
for i = 1, #pilotos do
  for _, golpe in ipairs{ .4, .8, 1.2, 1.6, 2.0 } do
    if sim.derrape(pilotos[i], golpe, true) then salvados = salvados + 1 end
    if not sim.derrape(pilotos[i], golpe, false) then perdidos = perdidos + 1 end
  end
end
assert(salvados >= 0.8 * #pilotos * 5, 'contravolante: solo salva ' .. salvados)
local tec = string.format('Trail braking: %.2f s contra %.2f s, frena %d m más tarde. Contravolante: salva %d de %d derrapes; sin él se pierden %d',
  tCon, tSin, sCon - sSin, salvados, #pilotos * 5, perdidos)
local mt, tt = tecnica.nuevaMemoria(), 0
for i = 1, 600 do
  local x = tecnica.calcular({ v = 30, vVertice = 20, distVertice = 40, ay = .6, deslizTras = 0, guinada = .3, guinadaEsperada = .3,
    direccion = 0, curva = 3, freno = i < 60 and .6 or 0 }, est, mt, 1 / 60)
  if i < 60 then assert(x.modo == 'BASE', 'no debe tocar el freno mientras la IA frena') end
  if x.modo == 'TRAIL' then tt = tt + 1 / 60 end
end
assert(tt > .5 and tt < 1, 'trail pegado: ' .. tt); n = n + 1

local real = { 1.55, 1.42, 1.45, 1.30, 1.38, 1.38, 1.40, 1.60 }
local salidas, tarde, vueltasNec, usoFinal = 0, 0, nil, 0
for _, conRef in ipairs{ true, false } do
  local semilla = {}
  for i = 1, 8 do semilla[i] = { agarre = 1.05, freno = 1.05, vMin = conRef and 60 * real[i] ^ .5 or nil } end
  local esc = ritmo.nuevaEscuela(curvas, semilla)
  local nec
  for vuelta = 1, 60 do
    local suma, cuenta = 0, 0
    for i = 1, 8 do
      if not curvas[i].enlaza then
        for auto = 1, 3 do
          local p = ritmo.nuevaPasada(esc[i])
          local uso = p.agarre / real[i]
          local v = 60 / 3.6 * math.min(p.agarre, real[i]) ^ .5 * (uso > 1 and 1 - 1.5 * (uso - 1) or 1) * (1 + (math.random() - .5) * .02)
          for _ = 1, 20 do ritmo.muestra(p, { v = v, desliz = 5, freno = .7, fuera = uso > 1.10, libre = true }, 50 / v / 20) end
          if uso > 1.10 then salidas = salidas + 1; if vuelta > 25 then tarde = tarde + 1 end end
          ritmo.cerrar(esc[i], p)
        end
        suma, cuenta = suma + math.min(esc[i].agarre / real[i], 1), cuenta + 1
      end
    end
    if not nec and suma / cuenta > .95 then nec = vuelta end
  end
  for i = 1, 8 do
    local u = esc[i].agarre / real[i]
    if not curvas[i].enlaza then assert(u > .90 and u < 1.09, 'ritmo mal en C' .. i .. ': ' .. u) end
  end
  if conRef then vueltasNec = nec end
  assert(nec and nec <= (conRef and 5 or 15), 'ritmo lento: ' .. tostring(nec))
  local copia = ritmo.cargar(ritmo.guardar(esc), curvas, semilla)
  assert(ritmo.guardar(copia) == ritmo.guardar(esc)); n = n + 1
end
assert(tarde == 0, 'sigue saliéndose: ' .. tarde); n = n + 1
tec = tec .. string.format('\nRitmo: llega al 95 %% del agarre real en %d vueltas con referencia; %d salidas de pista al buscar el límite y ninguna después de la vuelta 25', vueltasNec, salidas)
local e1 = ritmo.nuevaEscuela(curvas)
local pt = ritmo.nuevaPasada(e1[1]); for _ = 1, 9 do ritmo.muestra(pt, { v = 20, desliz = 1, freno = 0, fuera = false, libre = false }, .1) end
ritmo.cerrar(e1[1], pt); assert(e1[1].agarre == 1.05, 'no debe aprender con tráfico'); n = n + 1
local lento = ritmo.nuevaEscuela(curvas, { { agarre = 1, freno = 1.1, vMin = 100 } })
local pl = ritmo.nuevaPasada(lento[1]); for _ = 1, 9 do ritmo.muestra(pl, { v = 12, desliz = 20, freno = .9, fuera = false, libre = true }, .1) end
assert(ritmo.cerrar(lento[1], pl) == 'pasado' and lento[1].freno < 1.1 and lento[1].agarre == 1, 'si llega pasado debe frenar antes'); n = n + 1
assert(ritmo.grupo(curvas, 5) == 6 and ritmo.grupo(curvas, 6) == 6); n = n + 1

local tm, pos, tot, listas = tel.nueva(), .97, 0, 0
for i = 1, 60 * 200 do
  pos = (pos + 1 / 60 / 65) % 1
  local x = tel.paso(tm, curvas, pos, 90, 1 / 60)
  if x then listas = listas + 1; tot = 0; for _, d in ipairs(x) do tot = tot + d.t end; assert(#x == 8 and math.abs(tot - 65) < .1, 'tramos suman ' .. tot) end
end
assert(listas >= 2, 'telemetría sin vueltas'); n = n + 1
local l = {}; for e, c in pairs(visto) do l[#l + 1] = string.format('%s %.1f%%', e, 100 * c / pasos) end; table.sort(l)
return string.format('%d casos y %d situaciones al azar; %.2f cambios de estado por segundo\n%s\n%s', n, pasos, porSeg, table.concat(l, ' | '), tec)
