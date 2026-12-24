local M = {}

M.cfg = {
  gapAtaque = 0.9, gapSeguir = 1.6, gapDefensa = 0.7, gapParalelo = 0.22,
  tPeligro = 0.35, largoAuto = 4.3,
  zonaMin = 0.35,
  maniobraMax = 7,
  minEstado = 0.6,
  tLargada = 9,
}

local function lim(x, a, b) return x < a and a or x > b and b or x end

function M.nuevaMemoria(semilla)
  return { estado = 'RITMO', t = 0, lado = 0, objetivo = -1, defendio = 0, error = 0, curvaError = 0,
           rng = (semilla or 1) * 7919 % 2147483647 + 1 }
end

local function azar(m)
  m.rng = (m.rng * 16807) % 2147483647
  return m.rng / 2147483647
end

local function pasar(m, e) if m.estado ~= e then m.estado, m.t = e, 0 end end

local function interior(c) return c.lado == 'izquierda' and -1 or 1 end
local function libre(s, lado) if lado < 0 then return not s.ocupadoIzq end return not s.ocupadoDer end

function M.probabilidad(s, p, c)
  local x = 0.10 + 0.45 * c.zona + 0.055 * lim(s.cierreDel, -4, 7) + 0.25 * (1 - lim(s.gapDel / M.cfg.gapAtaque, 0, 1))
  if s.latDel * interior(c) > 0.35 then x = x - 0.22 end
  return lim(x, 0.02, 0.95)
end

function M.utilidad(s, p, c)
  local prob = M.probabilidad(s, p, c)
  local urgencia = s.vueltasRestantes <= 1 and 0.18 or s.vueltasRestantes <= 3 and 0.08 or 0
  local costo = 1.15 - 0.55 * p.agresividad - urgencia
  local espera = 0.22 * p.paciencia * (1 - c.zona) * (urgencia > 0 and 0.4 or 1)
  return prob - (1 - prob) * costo - espera, prob
end

local function elegirLado(s, c)
  local i = interior(c)
  if libre(s, i) and s.latDel * i <= 0.45 then return i, 'interior' end
  if libre(s, -i) and c.exterior then return -i, 'exterior' end
end

function M.decidir(s, p, m, c, iCurva, dt)
  local k = M.cfg
  m.t = m.t + dt

  if m.curvaError ~= iCurva then
    m.curvaError = iCurva
    m.error = azar(m) < 0.10 * (1 - p.consistencia) * (s.gapTras < 0.5 and 2 or 1) and 0.05 or 0
  end

  local o = { lat = 0, freno = 1, gas = 1, cautela = 1, motivo = '' }
  local choque = s.cierreDel > 2 and s.gapDel < k.gapSeguir and math.abs(s.latDel - s.lat) < 0.55
    and (s.distDel - k.largoAuto) / s.cierreDel < k.tPeligro

  if s.tCarrera < k.tLargada and not choque then
    pasar(m, 'LARGADA')
  elseif choque and m.estado ~= 'ATACAR' then
    pasar(m, 'EVITAR')
  elseif s.ocupadoIzq or s.ocupadoDer then
    if m.estado ~= 'ATACAR' then pasar(m, 'PARALELO') end
  elseif s.banderaAzul then
    pasar(m, 'CEDER')
  end

  if m.estado == 'ATACAR' then
    if s.idDel ~= m.objetivo and not s.ocupadoIzq and not s.ocupadoDer then
      pasar(m, 'RITMO')
    elseif m.t > k.maniobraMax or (s.enCurva and s.gapDel > 0.45 and not s.ocupadoIzq and not s.ocupadoDer) then
      pasar(m, 'CRUCE')
    elseif not libre(s, m.lado) then
      pasar(m, 'EVITAR')
    end
  end

  local seguro = m.estado == 'EVITAR' and choque or m.estado == 'PARALELO' and (s.ocupadoIzq or s.ocupadoDer)
    or m.estado == 'LARGADA' and s.tCarrera < k.tLargada or m.estado == 'CEDER' and s.banderaAzul
  local cruzando = m.estado == 'CRUCE' and m.t < 2.2
  if m.estado ~= 'ATACAR' and not seguro and not cruzando and (m.t >= k.minEstado or m.estado == 'RITMO') then
    if s.gapDel < k.gapSeguir then
      local u, prob = M.utilidad(s, p, c)
      local lado, tipo = elegirLado(s, c)
      if c.zona >= k.zonaMin and lado and s.gapDel < k.gapAtaque and u > 0 and not s.enCurva and s.tFrenada < 2.6 then
        m.lado, m.tipo, m.objetivo, m.prob = lado, tipo, s.idDel, prob
        pasar(m, 'ATACAR')
      elseif not s.enCurva and s.tFrenada > 2.6 and s.gapDel < k.gapAtaque then
        pasar(m, 'REBUFO')
      elseif s.tFrenada < 2.6 and c.salida >= 0.6 then
        pasar(m, 'PREPARAR')
      else pasar(m, 'SEGUIR') end
    elseif s.gapTras < k.gapDefensa and s.cierreTras > 0.3 and c.zona >= k.zonaMin and not s.enCurva
      and s.tFrenada < 3.2 and p.defensa > 0.5 then
      if m.defendio ~= iCurva or m.estado == 'DEFENDER' then
        if m.estado ~= 'DEFENDER' then m.lado = interior(c) end
        m.defendio = iCurva
        if libre(s, m.lado) then pasar(m, 'DEFENDER') end
      end
    else pasar(m, 'RITMO') end
  end

  local e = m.estado
  if e == 'EVITAR' then
    local l = s.latDel >= s.lat and -1 or 1
    if not libre(s, l) then l = -l end
    o.lat = libre(s, l) and lim(s.lat + 0.5 * l, -0.85, 0.85) or s.lat
    o.freno, o.gas, o.cautela = 0.90, 0.75, 1.5
  elseif e == 'PARALELO' then
    o.lat = s.ocupadoIzq and s.ocupadoDer and s.lat or s.ocupadoIzq and 0.6 or -0.6
    o.freno, o.cautela = 0.95, 0.6
  elseif e == 'LARGADA' then
    o.lat, o.freno, o.cautela = s.carrilLargada, 0.95, 1
  elseif e == 'CEDER' then
    o.lat, o.gas = -0.7 * interior(c), 0.8
    if not libre(s, -interior(c)) then o.lat = s.lat end
  elseif e == 'ATACAR' then
    o.lat = 0.75 * m.lado
    o.freno, o.cautela = 1.02 + 0.05 * p.agresividad, 0.25
  elseif e == 'CRUCE' then
    o.lat, o.freno, o.cautela = -0.35 * interior(c), 0.93, 0.8
  elseif e == 'REBUFO' then
    o.lat, o.cautela = lim(s.latDel, -0.8, 0.8), 0.35
  elseif e == 'PREPARAR' then
    o.freno, o.cautela = 0.95, 0.8
  elseif e == 'SEGUIR' then
    o.lat = (p.agresividad > 0.6 and not s.enCurva and libre(s, interior(c))) and 0.25 * interior(c) or 0
    o.cautela = 1.1 - 0.4 * p.agresividad
  elseif e == 'DEFENDER' then
    o.lat, o.freno = 0.55 * m.lado, 0.98
  end
  o.freno = o.freno * (0.97 + 0.03 * p.ritmo) + m.error
  o.estado = e
  return o
end

return M
