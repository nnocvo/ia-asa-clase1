-- SPDX-License-Identifier: GPL-3.0-only
-- Núcleo de decisiones. Lua puro: no toca el juego, por eso se prueba sin abrirlo.
-- Lateral: -1 = borde izquierdo, 0 = línea de carrera, +1 = borde derecho.
local M = {}

M.cfg = {
  gapAtaque = 0.9, gapSeguir = 1.6, gapDefensa = 0.7, gapParalelo = 0.22,
  tPeligro = 0.9,          -- s hasta el impacto que dispara EVITAR
  zonaMin = 0.35,          -- por debajo de esta nota no se ataca nunca
  maniobraMax = 7,         -- s antes de abortar un ataque
  minEstado = 0.6,         -- s mínimos en un estado (evita zigzag)
  tLargada = 9,            -- s manteniendo carril tras la largada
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

-- Lado interior de la curva: -1 izquierda, +1 derecha
local function interior(c) return c.lado == 'izquierda' and -1 or 1 end
local function libre(s, lado) if lado < 0 then return not s.ocupadoIzq end return not s.ocupadoDer end

-- Probabilidad estimada de completar el adelantamiento
function M.probabilidad(s, p, c)
  local x = 0.10 + 0.45 * c.zona + 0.055 * lim(s.cierreDel, -4, 7) + 0.25 * (1 - lim(s.gapDel / M.cfg.gapAtaque, 0, 1))
  if s.latDel * interior(c) > 0.35 then x = x - 0.22 end   -- el rival ya cerró el interior
  return lim(x, 0.02, 0.95)
end

-- ¿Vale la pena? Ganancia esperada contra costo de un choque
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

--[[ s: gapDel/gapTras (s), cierreDel/cierreTras (m/s, + se acercan), latDel/latTras, lat (propio),
     idDel, ocupadoIzq/ocupadoDer, tFrenada (s hasta frenar), enCurva, vueltasRestantes,
     tCarrera (s), banderaAzul, carrilLargada ]]
function M.decidir(s, p, m, c, iCurva, dt)
  local k = M.cfg
  m.t = m.t + dt

  -- Error humano: se sortea una vez por curva
  if m.curvaError ~= iCurva then
    m.curvaError = iCurva
    m.error = azar(m) < 0.10 * (1 - p.consistencia) * (s.gapTras < 0.5 and 2 or 1) and 0.05 or 0
  end

  local o = { lat = 0, freno = 1, gas = 1, cautela = 1, motivo = '' }
  local choque = s.cierreDel > 2 and s.gapDel < k.gapSeguir and math.abs(s.latDel - s.lat) < 0.55
    and s.distDel / s.cierreDel < k.tPeligro

  -- 1. Seguridad: siempre manda
  if choque and m.estado ~= 'ATACAR' then
    pasar(m, 'EVITAR')
  elseif (s.ocupadoIzq or s.ocupadoDer) and m.estado ~= 'LARGADA' then
    if m.estado ~= 'ATACAR' then pasar(m, 'PARALELO') end
  elseif s.tCarrera < k.tLargada then
    pasar(m, 'LARGADA')
  elseif s.banderaAzul then
    pasar(m, 'CEDER')
  end

  -- 2. Maniobra comprometida: se termina o se aborta, no se cambia de idea
  if m.estado == 'ATACAR' then
    if s.idDel ~= m.objetivo and not s.ocupadoIzq and not s.ocupadoDer then
      pasar(m, 'RITMO')                                   -- adelantamiento completo
    elseif m.t > k.maniobraMax or (s.enCurva and s.gapDel > 0.45 and not s.ocupadoIzq and not s.ocupadoDer) then
      pasar(m, 'CRUCE')                                   -- no alcanzó: buscar mejor salida
    elseif not libre(s, m.lado) then
      pasar(m, 'EVITAR')                                  -- cerraron la puerta
    end
  end

  -- 3. Decisión táctica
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
        m.defendio = iCurva                               -- un solo movimiento por recta
        if libre(s, m.lado) then pasar(m, 'DEFENDER') end
      end
    else pasar(m, 'RITMO') end
  end

  -- 4. Técnica de conducción de cada estado
  local e = m.estado
  if e == 'EVITAR' then
    local l = s.latDel >= s.lat and -1 or 1
    if not libre(s, l) then l = -l end
    o.lat = libre(s, l) and lim(s.lat + 0.5 * l, -0.85, 0.85) or s.lat
    o.freno, o.gas, o.cautela = 0.85, 0.55, 2
  elseif e == 'PARALELO' then                             -- dejar un auto de espacio
    o.lat = s.ocupadoIzq and s.ocupadoDer and s.lat or s.ocupadoIzq and 0.6 or -0.6
    o.freno, o.cautela = 0.95, 0.6
  elseif e == 'LARGADA' then
    o.lat, o.freno, o.cautela = s.carrilLargada, 0.90, 1.4
  elseif e == 'CEDER' then
    o.lat, o.gas = -0.7 * interior(c), 0.8
    if not libre(s, -interior(c)) then o.lat = s.lat end
  elseif e == 'ATACAR' then                               -- frenada tardía
    o.lat = 0.75 * m.lado
    o.freno, o.cautela = 1.02 + 0.05 * p.agresividad, 0.25
  elseif e == 'CRUCE' then                                -- entrar abierto, salir antes
    o.lat, o.freno, o.cautela = -0.35 * interior(c), 0.93, 0.8
  elseif e == 'REBUFO' then                               -- ocultarse detrás del rival
    o.lat, o.cautela = lim(s.latDel, -0.8, 0.8), 0.35
  elseif e == 'PREPARAR' then                             -- sacrificar entrada, ganar salida
    o.freno, o.cautela = 0.95, 0.8
  elseif e == 'SEGUIR' then                               -- mostrarse para presionar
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
