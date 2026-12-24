-- SPDX-License-Identifier: GPL-3.0-only
-- Técnica de pilotaje: trail braking y contravolante. Lua puro, se prueba sin el juego.
-- Convención interna: izquierda positiva. Ángulos en radianes, aceleración en g.
local M = {}

M.cfg = {
  ayMax = 1.0,            -- agarre lateral útil (g); ajustar con telemetría
  frenoMax = 0.80,        -- freno máximo en recta, sin ABS
  trail = 0.70,           -- cuánto se arriesga; el círculo teórico permite más, la cola no
  frenoMin = 0.06,        -- roce final hacia el vértice
  entra = math.rad(8),  -- deslizamiento trasero que activa el contravolante
  sale = math.rad(3.5),
  gananciaDesliz = 1.5, gananciaGuinada = 0.18,
  correccionMax = math.rad(22),
  gasTraccion = 0.40,     -- en tracción delantera, algo de gas endereza el auto
}

local function lim(x, a, b) return x < a and a or x > b and b or x end

function M.nuevaMemoria() return { desliza = false, espera = 0, calma = 0, trail = false } end

--[[ e: v, vVertice (m/s), distVertice (m), ay (g), deslizTras (rad), guinada, guinadaEsperada (rad/s),
     direccion (rad, volante que pide la línea), frenando (bool, la zona de frenada ya empezó)
     Devuelve nil en lo que no quiere tocar: { freno, gas, volante (rad en las ruedas, total), modo } ]]
function M.calcular(e, p, m, dt)
  local k, o = M.cfg, { modo = 'BASE' }
  if e.v < 8 then m.desliza, m.trail, m.espera = false, false, 0; return o end

  -- Contravolante: tiene prioridad sobre todo lo demás
  local fuerte = math.abs(e.deslizTras) > k.entra and math.abs(e.guinada) > math.abs(e.guinadaEsperada) * 1.1
  if fuerte then m.espera = m.espera + dt elseif not m.desliza then m.espera = 0 end
  local reaccion = 0.05 + 0.15 * (1 - p.consistencia)     -- segundos que tarda en darse cuenta
  if fuerte and m.espera >= reaccion then m.desliza = true end
  if m.desliza then
    m.calma = math.abs(e.deslizTras) < k.sale and m.calma + dt or 0
    if m.calma > 0.15 then m.desliza, m.espera, m.calma = false, 0, 0
    else
      local mano = 0.75 + 0.25 * p.consistencia
      -- se suma a la dirección que pide la línea: corrige la cola sin olvidar la curva
      local d = lim(math.abs(e.deslizTras) - k.sale, 0, 1) * (e.deslizTras < 0 and -1 or 1)
      local c = lim(mano * (k.gananciaDesliz * d - k.gananciaGuinada * (e.guinada - e.guinadaEsperada)), -k.correccionMax, k.correccionMax)
      o.volante = e.direccion + c
      o.freno, o.gas, o.modo = 0, k.gasTraccion, 'CONTRAVOLANTE'
      m.trail = false
      return o
    end
  end

  -- Trail braking: el freno baja a medida que el neumático se ocupa de girar (círculo de fricción)
  local sobra = e.v - e.vVertice
  if e.frenando and e.distVertice > 0 and sobra > 0.5 then
    local usado = lim(math.abs(e.ay) / k.ayMax, 0, 0.98)
    if usado > 0.25 then m.trail = true end
    if m.trail then
      local pide = (e.v ^ 2 - e.vVertice ^ 2) / (2 * math.max(e.distVertice, 1)) / 9.81
      o.freno = lim(math.min(pide, k.frenoMax * k.trail * (1 - usado)), k.frenoMin, k.frenoMax)
      o.gas, o.modo = 0, 'TRAIL'
    end
  else m.trail = false end
  return o
end

return M
