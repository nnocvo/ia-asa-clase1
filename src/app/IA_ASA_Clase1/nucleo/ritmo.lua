local M = {}

M.cfg = {
  paso = 0.02, pasadas = 4, mejora = 0.03,
  margenFabrica = 0.08, margenNuevo = 0.50,
  castigo = 0.04, base = 1.10,
}

local function lim(x, a, b) return x < a and a or x > b and b or x end

function M.nuevaEscuela(curvas, fabrica)
  local e, k = {}, M.cfg
  for i in ipairs(curvas) do
    local f = fabrica and fabrica[i]
    local base, margen = f and f.agarre or k.base, f and k.margenFabrica or k.margenNuevo
    e[i] = { agarre = base, freno = f and f.freno or 1.05, piso = math.max(base - margen, 0.8), techo = base + margen,
             suma = 0, n = 0, dir = 1, fallos = 0, pasadas = 0 }
  end
  return e
end

function M.grupo(curvas, i)
  while curvas[i].enlaza do i = i % #curvas + 1 end
  return i
end

function M.zonaDeNota(curvas, pos)
  local z = #curvas
  for i, c in ipairs(curvas) do if pos >= c.frenada then z = i end end
  return M.grupo(curvas, pos < curvas[1].frenada and #curvas or z)
end

function M.nuevaPasada(agarre) return { agarre = agarre, t = 0, libre = true, fuera = false } end

function M.muestra(p, dt, libre, fuera)
  p.t = p.t + dt
  p.libre = p.libre and libre
  p.fuera = p.fuera or fuera
end

local function mover(z, a)
  z.agarre, z.suma, z.n = lim(a, z.piso, z.techo), 0, 0
end

function M.cerrar(z, p, completa)
  local k = M.cfg
  if math.abs(p.agarre - z.agarre) > 0.004 then return 'viejo' end
  if p.fuera then
    z.techo = math.max(z.agarre - k.paso / 2, z.piso)
    z.mejor, z.fijo = nil, false
    mover(z, z.agarre - k.castigo)
    return 'fuera'
  end
  if not p.libre or not completa then return 'trafico' end
  z.pasadas = z.pasadas + 1
  if z.fijo then return 'fijo' end
  z.suma, z.n = z.suma + p.t, z.n + 1
  if z.n < k.pasadas then return 'mide' end

  local media = z.suma / z.n
  if not z.mejor or media < z.mejor - k.mejora then
    z.mejor, z.mejorAgarre, z.fallos = media, z.agarre, 0
    local antes = z.agarre
    mover(z, z.agarre + z.dir * k.paso)
    if z.agarre == antes then z.fijo = true end
    return 'mejora'
  end
  z.fallos, z.dir = z.fallos + 1, -z.dir
  if z.fallos >= 2 then
    mover(z, z.mejorAgarre)
    z.fijo = true
  else
    mover(z, z.mejorAgarre + z.dir * k.paso)
  end
  return 'peor'
end

function M.guardar(e)
  local t = {}
  for i, z in ipairs(e) do t[i] = string.format('%.3f/%.3f', z.mejorAgarre or z.agarre, z.techo) end
  return table.concat(t, ',')
end

function M.texto(e)
  local t = {}
  for i, z in ipairs(e) do t[i] = string.format('C%d=%.2f/%.2f/%.2f/%.2f', i, z.agarre, z.mejorAgarre or 0, z.techo, z.freno) end
  return table.concat(t, ' ')
end

function M.cargar(txt, curvas, fabrica)
  local e, i = M.nuevaEscuela(curvas, fabrica), 0
  for a, t in (txt or ''):gmatch('([%d.]+)/([%d.]+)') do
    i = i + 1
    if e[i] then
      e[i].techo = lim(tonumber(t), e[i].piso, e[i].techo)
      e[i].agarre = lim(tonumber(a), e[i].piso, e[i].techo)
    end
  end
  return i == #curvas and e or M.nuevaEscuela(curvas, fabrica)
end

return M
