local M = {}

M.cfg = {
  ayMax = 1.0,
  frenoMax = 0.80,
  trail = 0.70,
  trailMax = 0.9,
  frenoMin = 0.06,
  entra = math.rad(8),
  sale = math.rad(3.5),
  gananciaDesliz = 1.5, gananciaGuinada = 0.18,
  correccionMax = math.rad(22),
  gasTraccion = 0.40,
  pieGas = 0.50, pieFreno = 0.04, pieEntra = 8, pieMax = 1.2,
}

local function lim(x, a, b) return x < a and a or x > b and b or x end

function M.nuevaMemoria() return { desliza = false, espera = 0, calma = 0, trail = false } end

function M.calcular(e, p, m, dt)
  local k, o = M.cfg, { modo = 'BASE' }
  if e.v < 8 then m.desliza, m.trail, m.espera = false, false, 0; return o end

  local fuerte = math.abs(e.deslizTras) > k.entra and math.abs(e.guinada) > math.abs(e.guinadaEsperada) * 1.1
  if fuerte then m.espera = m.espera + dt elseif not m.desliza then m.espera = 0 end
  local reaccion = 0.05 + 0.15 * (1 - p.consistencia)
  if fuerte and m.espera >= reaccion then m.desliza = true end
  if m.desliza then
    m.calma = math.abs(e.deslizTras) < k.sale and m.calma + dt or 0
    if m.calma > 0.15 then m.desliza, m.espera, m.calma = false, 0, 0
    else
      local mano = 0.75 + 0.25 * p.consistencia
      local d = lim(math.abs(e.deslizTras) - k.sale, 0, 1) * (e.deslizTras < 0 and -1 or 1)
      local c = lim(mano * (k.gananciaDesliz * d - k.gananciaGuinada * (e.guinada - e.guinadaEsperada)), -k.correccionMax, k.correccionMax)
      o.volante = e.direccion + c
      o.freno, o.gas, o.modo = 0, k.gasTraccion, 'CONTRAVOLANTE'
      m.trail = false
      return o
    end
  end

  if m.curva ~= e.curva then m.curva, m.armado, m.trail, m.hecho, m.t = e.curva, false, false, false, 0 end
  if not m.trail and e.freno > 0.25 then m.armado = true end
  local sobra = e.vVertice and e.v - e.vVertice or 0
  local usado = lim(math.abs(e.ay) / k.ayMax, 0, 0.98)
  if m.armado and not m.trail and not m.hecho and e.freno < 0.08 then
    if usado > 0.2 and sobra > 1 and e.distVertice > 0 then m.trail, m.t = true, 0 else m.hecho = true end
  end
  if m.trail then
    m.t = m.t + dt
    if m.t > k.trailMax or sobra < 0.4 or e.distVertice <= 0 then m.trail, m.hecho = false, true
    else
      o.freno = lim(k.frenoMax * k.trail * (1 - usado) * (1 - m.t / k.trailMax), k.frenoMin, k.frenoMax)
      o.gas, o.modo = 0, 'TRAIL'
    end
  end
  return o
end

function M.pieIzquierdo(e, m, dt)
  local k = M.cfg
  if m.curva ~= e.curva then m.curva, m.activo, m.hecho, m.t = e.curva, false, false, 0 end
  if not m.activo and not m.hecho and e.enCurva and e.v > 8 and e.freno < 0.05 and e.gas < k.pieGas and e.desliz > k.pieEntra then
    m.activo, m.t = true, 0
  end
  if not m.activo then return nil end
  m.t = m.t + dt
  if m.t > k.pieMax or not e.enCurva then m.activo, m.hecho = false, true; return nil end
  return { gas = k.pieGas, freno = k.pieFreno }
end

return M
