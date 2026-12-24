-- Modelo de bicicleta con tracción delantera, transferencia de carga y neumático que satura.
-- Valores aproximados de un turismo 1.6: sirven para comparar técnicas, no para predecir tiempos.
local T, pilotos = ...
local m, Iz, a, b, h, g, mu = 950, 1250, 0.95, 1.50, 0.50, 9.81, 1.10
local L = a + b
local function neu(alfa, Fz, Fx)
  local cap = math.sqrt(math.max((mu * Fz) ^ 2 - Fx ^ 2, (0.25 * mu * Fz) ^ 2))
  return -cap * math.sin(1.45 * math.atan(13.5 * alfa))
end
local function paso(c, delta, freno, gas, dt)
  local ax = c.ax or 0
  local Fzf, Fzr = m * (g * b - ax * h) / L, m * (g * a + ax * h) / L
  local Fxf = gas * math.min(75e3 / math.max(c.vx, 8), 0.6 * mu * Fzf) - freno * 0.80 * mu * m * g
  local Fxr = -freno * 0.20 * mu * m * g
  Fxf = math.max(Fxf, -mu * Fzf * .97); Fxr = math.max(Fxr, -mu * Fzr * .97)
  local af, ar = math.atan((c.vy + a * c.r) / c.vx) - delta, math.atan((c.vy - b * c.r) / c.vx)
  local Fyf, Fyr = neu(af, Fzf, Fxf), neu(ar, Fzr, Fxr)
  local axn = (Fxf * math.cos(delta) - Fyf * math.sin(delta) + Fxr - .43 * c.vx ^ 2) / m
  c.ax = ax + (axn - ax) * math.min(dt / .06, 1)
  c.ay = (Fyf * math.cos(delta) + Fxf * math.sin(delta) + Fyr) / m
  c.vx = math.max(c.vx + (axn + c.vy * c.r) * dt, 1)
  c.vy = c.vy + (c.ay - c.vx * c.r) * dt
  c.r = c.r + (a * (Fyf * math.cos(delta) + Fxf * math.sin(delta)) - b * Fyr) / Iz * dt
  c.psi = c.psi + c.r * dt
  c.x = c.x + (c.vx * math.cos(c.psi) - c.vy * math.sin(c.psi)) * dt
  c.y = c.y + (c.vx * math.sin(c.psi) + c.vy * math.cos(c.psi)) * dt
  c.atras = ar
end
local R = {}

-- 1) Trompo: el auto recibe un golpe de guiñada a 90 km/h en curva
function R.derrape(piloto, golpe, conTecnica)
  local c = { vx = 25, vy = 0, r = 0, psi = 0, x = 0, y = 0 }
  local mem, dt, maxB = T.nuevaMemoria(), .002, 0
  local delta, dv = 0, 0
  for i = 1, 2500 do
    local t = i * dt
    local base = t < 2.0 and math.min(t / .5, 1) * 0.045 or math.max(0.045 - (t - 2) * .06, 0)
    if t >= 1.5 and t < 1.7 then c.r = c.r + golpe * dt / .2 end
    local o = conTecnica and T.calcular({ v = c.vx, vVertice = 0, distVertice = -1, ay = (c.ay or 0) / g, deslizTras = c.atras or 0,
      guinada = c.r, guinadaEsperada = c.vx * base / (L + .0025 * c.vx ^ 2), direccion = base, frenando = false }, piloto, mem, dt) or {}
    local quiere = o.volante or base
    delta = delta + math.max(-7 * dt, math.min(7 * dt, quiere - delta))     -- velocidad real de manos
    paso(c, delta, o.freno or 0, o.gas or .2, dt)
    if t > 1.5 then maxB = math.max(maxB, math.abs(math.atan(c.vy / c.vx))) end
    if math.abs(math.atan(c.vy / c.vx)) > 1.0 then return false, 90 end
  end
  return math.abs(c.atras) < .1, math.deg(maxB)
end

-- 2) Entrada a una curva de radio decreciente hasta el vértice, con y sin trail braking
local kv, largoEsp, recta = 1 / 24, 45, 140
local function curvatura(s) return s < recta and 0 or s < recta + largoEsp and kv * (s - recta) / largoEsp or kv end
-- s0: metro donde empieza a frenar. Sin trail, suelta el freno en cuanto la curva carga el auto.
function R.entrada(trail, s0)
  local vv = math.sqrt(.88 * mu * g / kv)
  local px, py, ps, ruta = 0, 0, 0, {}
  for i = 0, 1200 do ruta[i] = { px, py, ps }; ps = ps + curvatura(i * .25) * .25; px = px + math.cos(ps) * .25; py = py + math.sin(ps) * .25 end
  local c = { vx = 36, vy = 0, r = 0, psi = 0, x = 0, y = 0 }
  local mem, dt, s, t, err, delta, vmin, modos = T.nuevaMemoria(), .002, 0, 0, 0, 0, 99, {}
  local frenando, listo = false, false
  while s < recta + largoEsp + 25 and t < 20 do
    local i = math.min(math.floor(s / .25), 1190)
    local best, bd = i, 1e9
    for j = math.max(i - 6, 0), i + 8 do local d = (ruta[j][1] - c.x) ^ 2 + (ruta[j][2] - c.y) ^ 2; if d < bd then best, bd = j, d end end
    s = best * .25
    local q = ruta[best]; local e = -(c.x - q[1]) * math.sin(q[3]) + (c.y - q[2]) * math.cos(q[3])
    err = math.max(err, math.abs(e))
    local v = c.vx; local k = curvatura(s + v * .12)
    local quiere = k * (L + .004 * v ^ 2) - .10 * e - .9 * (c.psi + math.atan(c.vy / v) - q[3] - k * v * .05)
    if s >= s0 and not listo then frenando = true end
    local freno, gas = 0, frenando and 0 or 1
    if frenando and v <= vv + .1 then frenando, listo = false, true end
    if frenando and (trail or math.abs(c.ay or 0) < .25 * g) then freno = .80 end
    if listo then gas = .25 end                                 -- mantiene hasta pasar el vértice
    if trail then
      local o = T.calcular({ v = v, vVertice = vv, distVertice = recta + largoEsp - s, ay = (c.ay or 0) / g, deslizTras = c.atras or 0,
        guinada = c.r, guinadaEsperada = v * k, direccion = quiere, frenando = frenando }, pilotos[2], mem, dt)
      freno, gas = o.freno or freno, o.gas or gas; if o.volante then quiere = o.volante end
      modos[o.modo] = (modos[o.modo] or 0) + dt
    end
    delta = delta + math.max(-7 * dt, math.min(7 * dt, math.max(-.6, math.min(.6, quiere)) - delta))
    paso(c, delta, freno, gas, dt); t = t + dt; vmin = math.min(vmin, c.vx)
    if math.abs(c.vy / c.vx) > 1 then return 99, 99, 0, modos end
  end
  return t, err, vmin * 3.6, modos
end
return R
