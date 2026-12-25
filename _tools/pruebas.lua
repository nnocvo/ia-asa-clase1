local M, curvas, pilotos, sim, ritmo, tel, tecnica, fabrica = ...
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

local fab = fabrica.chevrolet_corsa
assert(#fab == #curvas, 'falta ritmo de fábrica'); n = n + 1
local function correr(optimo, base, vueltas)
  local esc, primera, ultima = ritmo.nuevaEscuela(curvas, base), nil, nil
  for v = 1, vueltas do
    local pierde = 0
    for i = 1, 8 do
      if not curvas[i].enlaza then
        for auto = 1, 2 do
          local d = esc[i].agarre - optimo[i]
          local p = ritmo.nuevaPasada(esc[i].agarre)
          ritmo.muestra(p, 10 + 12 * d * d + (math.random() - .5) * .10, true, d > .16)
          pierde = pierde + 12 * d * d / 2
          ritmo.cerrar(esc[i], p, true)
        end
      end
    end
    primera, ultima = primera or pierde, pierde
  end
  return primera, ultima, esc
end
local opt, opt2 = {}, {}
for i = 1, 8 do opt[i], opt2[i] = fab[i].agarre + (i % 2 == 0 and .05 or -.05), 1.10 + .03 * i end
local ini, fin, escF = correr(opt, fab, 60)
assert(ini < .3, 'de fábrica debe partir cerca del óptimo: ' .. ini); n = n + 1
assert(fin <= ini + .02, 'aprender no puede empeorar: ' .. ini .. ' a ' .. fin); n = n + 1
for i, z in ipairs(escF) do assert(math.abs(z.agarre - fab[i].agarre) <= .0801, 'se alejó de fábrica en C' .. i) end; n = n + 1
local ini2, fin2 = correr(opt2, nil, 150)
assert(fin2 < ini2 * .35, 'auto desconocido no aprende: ' .. ini2 .. ' a ' .. fin2); n = n + 1
local copia = ritmo.cargar(ritmo.guardar(escF), curvas, fab)
for i in ipairs(copia) do assert(math.abs(copia[i].agarre - (escF[i].mejorAgarre or escF[i].agarre)) < .002) end; n = n + 1
local z1 = ritmo.nuevaEscuela(curvas, fab)[6]
local antes = z1.agarre
local pf = ritmo.nuevaPasada(antes); ritmo.muestra(pf, 9, true, true)
assert(ritmo.cerrar(z1, pf, true) == 'fuera' and z1.agarre < antes and z1.techo < antes, 'tras salirse debe bajar'); n = n + 1
local pt = ritmo.nuevaPasada(z1.agarre); ritmo.muestra(pt, 5, false, false)
assert(ritmo.cerrar(z1, pt, true) == 'trafico'); n = n + 1
assert(ritmo.zonaDeNota(curvas, .02) == 8 and ritmo.zonaDeNota(curvas, .15) == 1 and ritmo.zonaDeNota(curvas, .805) == 6
  and ritmo.zonaDeNota(curvas, .86) == 6 and ritmo.zonaDeNota(curvas, .99) == 8, 'la nota debe llegar hasta la frenada siguiente'); n = n + 1
tec = tec .. string.format('\nRitmo de fábrica: parte a %.2f s por vuelta del óptimo simulado y no se aleja; auto desconocido: de %.2f a %.2f s', ini, ini2, fin2)

local mp, tp = {}, 0
for i = 1, 300 do
  local x = tecnica.pieIzquierdo({ curva = 4, enCurva = true, v = 15, freno = 0, gas = .1, desliz = 10 }, mp, 1 / 60)
  if x then tp = tp + 1 / 60; assert(x.gas > x.freno * 5) end
end
assert(tp > 1 and tp < 1.3, 'pie izquierdo pegado: ' .. tp); n = n + 1
assert(not tecnica.pieIzquierdo({ curva = 5, enCurva = true, v = 15, freno = .5, gas = 0, desliz = 10 }, mp, .1), 'no debe tocar una frenada'); n = n + 1

local tz, vueltasTz = tel.nuevaTraza(400), 0
for i = 0, 60 * 130 do
  local pz = (i / 60 / 60) % 1
  local x = tel.trazar(tz, pz, function() return { 100.5, -20.25, 88, .5, .04, -30 } end)
  if x then
    vueltasTz = vueltasTz + 1
    local ls = tel.lineas(x, 400, 20)
    assert(#ls == 20 and ls[1]:find('^1 100.5,') and #ls[1] < 1000, 'traza mal escrita')
  end
end
assert(vueltasTz == 2, 'trazas: ' .. vueltasTz); n = n + 1

local tm, pos, tot, listas = tel.nueva(), .97, 0, 0
for i = 1, 60 * 200 do
  pos = (pos + 1 / 60 / 65) % 1
  local x = tel.paso(tm, curvas, pos, 90, 1 / 60)
  if x then listas = listas + 1; tot = 0; for _, d in ipairs(x) do tot = tot + d.t end; assert(#x == 8 and math.abs(tot - 65) < .1, 'tramos suman ' .. tot) end
end
assert(listas >= 2, 'telemetría sin vueltas'); n = n + 1
local l = {}; for e, c in pairs(visto) do l[#l + 1] = string.format('%s %.1f%%', e, 100 * c / pasos) end; table.sort(l)
return string.format('%d casos y %d situaciones al azar; %.2f cambios de estado por segundo\n%s\n%s', n, pasos, porSeg, table.concat(l, ' | '), tec)
