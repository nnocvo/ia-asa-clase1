local M = {}

M.cfg = {
  largo = 4.0, ancho = 1.95, margenLargo = 0.35, margenAncho = 0.25,
  paso = 0.12, pasos = 15, vista = 34, atras = 14, vistaCierre = 2.0,
  velLateral = 2.0, lento = 8, suelta = 6, retoma = 11, apuro = 0.65, borde = 0.9, medioAuto = 2.0, puerta = 2.2,
  frenaFuerte = 9, frena = 5,
  golpe = 90, cerca = 8, roce = 5, ajeno = 0.15, sostiene = 0.4,
  desvio = 0.5, cambio = 0.3, levantar = 0.5,
  variaInicial = 4, variaMax = 12,
}

local carriles = { -3.1, -2.2, -1.2, 0, 1.2, 2.2, 3.1 }
local pedales = { 1, 0.55, 0.15, -1 }

local function lim(x, a, b) return x < a and a or x > b and b or x end

function M.metros(lat, lados) return lat < 0 and lat * lados.izq or lat * lados.der end

function M.normal(m, lados)
  return lim(m < 0 and m / math.max(lados.izq, 0.3) or m / math.max(lados.der, 0.3), -1, 1)
end

function M.nuevoPerfil(fabrica)
  local p = { n = #fabrica, v = {}, lat = {}, curvas = {} }
  for i, kmh in ipairs(fabrica) do p.v[i], p.lat[i] = kmh / 3.6, 0 end
  return p
end

local function leer(t, n, pos)
  local x = (pos % 1) * n + 0.5
  local i = math.floor(x)
  local f = x - i
  return t[(i - 1) % n + 1] * (1 - f) + t[i % n + 1] * f
end

function M.velocidad(p, pos) return leer(p.v, p.n, pos) end

function M.varia(p, ic)
  local c = p.curvas[ic]
  return c and c.varia or M.cfg.variaInicial
end

function M.observar(p, curvas, pos, v, lat)
  local i = math.floor((pos % 1) * p.n) + 1
  if p.i and p.i ~= i and p.suma then
    local w, l, viejo = p.suma / p.cuenta, p.sumaLat / p.cuenta, p.v[p.i]
    if w > viejo * 0.6 and w < viejo * 1.5 then
      p.v[p.i] = viejo + (w > viejo and 0.4 or 0.15) * (w - viejo)
      p.lat[p.i] = p.lat[p.i] + 0.3 * (l - p.lat[p.i])
    end
    p.suma, p.sumaLat, p.cuenta = 0, 0, 0
  end
  p.i, p.suma, p.sumaLat, p.cuenta = i, (p.suma or 0) + v, (p.sumaLat or 0) + lat, (p.cuenta or 0) + 1

  local ic = 1
  for q, c in ipairs(curvas) do if pos <= c.vertice then ic = q; break end end
  if p.ic ~= ic then p.ic, p.pico, p.freno = ic, v, false end
  p.pico = math.max(p.pico, v)
  if not p.freno and p.pico > 12 and v < p.pico * 0.97 then
    p.freno = true
    local d = ((curvas[ic].vertice - pos) % 1) * curvas.largo
    local c = p.curvas[ic]
    if d < 130 then
      if not c then p.curvas[ic] = { media = d, varia = M.cfg.variaInicial }
      else
        c.varia = lim(0.7 * c.varia + 0.3 * 1.4 * math.abs(d - c.media), 1, M.cfg.variaMax)
        c.media = c.media + 0.3 * (d - c.media)
      end
    end
  end
end

local function futuro(r, curvas)
  local k, Lg = M.cfg, curvas.largo
  local ref = M.velocidad(r.perfil, r.pos)
  local ritmo = lim(r.v / ref, 0.82, 1.08)
  local x, v, lat = r.d, r.v, r.lat
  local ic = 1
  for q, c in ipairs(curvas) do if r.pos <= c.fin then ic = q; break end end
  local varia = M.varia(r.perfil, ic)
  local detenido = v < k.lento or v < ref * k.apuro
  local xs, vs, ls = {}, {}, {}
  for n = 1, k.pasos do
    local t = n * k.paso
    local pos = r.pos + (x - r.d) / Lg
    local tope = math.min(M.velocidad(r.perfil, pos), M.velocidad(r.perfil, pos + varia / Lg)) * ritmo
    if not detenido then
      if v > tope then v = math.max(tope, v - k.frenaFuerte * k.paso)
      else v = math.min(tope, v + (math.min(75 / v, 4) - 0.00044 * v * v) * k.paso) end
      if (r.a or 0) < -2.5 and t < 0.5 then v = math.min(v, math.max(r.v + r.a * t, 0)) end
    end
    x = x + v * k.paso
    if r.d > k.medioAuto and t > 0.3 then
      lat = lat + lim(leer(r.perfil.lat, r.perfil.n, pos) - lat, -1.5 * k.paso, 1.5 * k.paso)
    elseif t < 0.6 then lat = lat + (r.vLat or 0) * k.paso end
    xs[n], vs[n], ls[n] = x, v, lat
  end
  return { x = xs, v = vs, lat = ls, d = r.d }
end

local function costoContacto(k, dx, dy, v, r, n)
  local ax, ay = math.abs(dx), math.abs(dy)
  if ax >= k.largo + k.margenLargo or ay >= k.ancho + k.margenAncho then return 0, false end
  local pleno = ax < k.largo and ay < k.ancho
  if ax < k.puerta then return k.roce * (pleno and 1 or 0.35), false end
  local cierre = math.max(dx > 0 and v - r.v[n] or r.v[n] - v, 0)
  if not pleno then return k.cerca * (1 + cierre / 4), false end
  return k.golpe * (1 + cierre * cierre / 6) * (1.9 - 0.6 * n * k.paso), true
end

function M.aplicar(o, yo, vecinos, lados, curvas, mem)
  local k = M.cfg
  mem.libre = not yo.largada and (yo.v < k.suelta or mem.libre and yo.v < k.retoma) or false
  o.frena, o.respeta, o.libera = 0, false, mem.libre
  if mem.libre then
    o.lat, o.gas, o.freno, o.cautela, mem.lat = 0, 1, 1, 1, nil
    return o
  end
  if yo.largada and yo.v < k.suelta then return o end
  local quiere = M.metros(o.lat, lados)
  local rivales = {}
  for _, r in ipairs(vecinos) do
    if r.d > -k.atras and r.d < math.max(k.vista, 6 + (yo.v - r.v) * k.vistaCierre * 1.5) then
      rivales[#rivales + 1] = futuro(r, curvas)
    end
  end
  if #rivales == 0 then mem.lat = nil; return o end

  local izq, der = -math.max(lados.izq - k.borde, 0), math.max(lados.der - k.borde, 0)
  local opciones = { quiere, lim(yo.lat, izq, der) }
  for _, l in ipairs(carriles) do if l > izq and l < der then opciones[#opciones + 1] = l end end
  opciones[#opciones + 1] = izq
  opciones[#opciones + 1] = der

  local ritmo = lim(yo.v / M.velocidad(yo.perfil, yo.pos), 0.95, 1.08)
  local menor, mejorLat, mejorPedal = nil, quiere, 1
  for _, g in ipairs(pedales) do
    local xs, vs = {}, {}
    local x, v = 0, yo.v
    for n = 1, k.pasos do
      local tope = M.velocidad(yo.perfil, yo.pos + x / curvas.largo) * ritmo
      local a = g < 0 and -k.frena or math.min(75 / math.max(v, 5), 4) * g - 0.00044 * v * v - (1 - g) * 1.2
      v = math.max(math.min(v + a * k.paso, math.max(tope, v - k.frenaFuerte * k.paso)), 3)
      x = x + v * k.paso
      xs[n], vs[n] = x, v
    end
    for _, la in ipairs(opciones) do
      local costo = -x + k.desvio * math.abs(la - quiere) + k.cambio * math.abs(la - (mem.lat or quiere)) + (g < 0 and k.levantar or 0)
      local lat = yo.lat
      local mantiene = math.abs(la - yo.lat) < k.sostiene
      local golpeado = {}
      for n = 1, k.pasos do
        local mueve = k.velLateral * k.paso
        lat = lat + lim(la - lat, -mueve, mueve)
        for q = 1, #rivales do
          if not golpeado[q] then
            local r = rivales[q]
            local suma, golpe = costoContacto(k, r.x[n] - xs[n], r.lat[n] - lat, vs[n], r, n)
            costo = costo + suma * (r.d < -k.medioAuto and mantiene and k.ajeno or 1)
            golpeado[q] = golpe
          end
        end
      end
      if not menor or costo < menor then menor, mejorLat, mejorPedal = costo, la, g end
    end
  end

  mem.lat = mejorLat
  if mejorLat ~= quiere then o.lat = M.normal(mejorLat, lados); o.respeta = true end
  if mejorPedal < 1 then
    o.gas = math.min(o.gas, math.max(mejorPedal, 0))
    o.respeta = true
    if mejorPedal < 0 then o.frena = 1; o.freno = math.min(o.freno, 0.88) end
  end
  return o
end

return M
