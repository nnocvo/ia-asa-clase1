local M = {}

M.cfg = {
  pasoMin = 0.03, pasoMax = 0.12, pasoLibre = 0.02,
  tolerancia = 0.12, fallasParaVolver = 2,
  castigoSalida = 0.08, valorSalida = 0.035,
  muyLento = 0.72,
  agarre = { 0.85, 1.90 }, freno = { 0.85, 1.25 },
}

local function lim(x, a, b) return x < a and a or x > b and b or x end

function M.nuevaEscuela(curvas, semilla)
  local e = {}
  for i in ipairs(curvas) do
    local s = semilla and semilla[i] or {}
    e[i] = { agarre = s.agarre or 1.05, freno = s.freno or 1.05, techo = M.cfg.agarre[2], fallas = 0, pasadas = 0,
             refMin = s.vMin and s.vMin / 3.6, refT = 1e9 }
  end
  return e
end

function M.grupo(curvas, i)
  while curvas[i].enlaza do i = i % #curvas + 1 end
  return i
end

function M.nuevaPasada(zona)
  return { agarre = zona.agarre, freno = zona.freno, t = 0, vMin = 999, vSal = 0, desliz = 0, frenoMax = 0, fuera = false, libre = true, muestras = 0 }
end

function M.muestra(p, m, dt)
  p.t = p.t + dt
  p.vMin = math.min(p.vMin, m.v)
  p.vSal = m.v
  p.desliz = math.max(p.desliz, m.desliz)
  p.frenoMax = math.max(p.frenoMax, m.freno)
  p.fuera = p.fuera or m.fuera
  p.libre = p.libre and m.libre
  p.muestras = p.muestras + 1
end

function M.referencia(zona, t, vMin)
  if t < zona.refT then
    zona.refT = t
    if not zona.refMin or vMin > zona.refMin then zona.refMin = vMin end
  end
end

function M.cerrar(zona, p)
  local k = M.cfg
  if not p.libre or p.muestras < 5 then return 'trafico' end
  if math.abs(p.agarre - zona.agarre) > 0.005 then return 'viejo' end
  zona.pasadas = zona.pasadas + 1

  if p.fuera then
    zona.techo = math.max(p.agarre - 0.02, k.agarre[1])
    zona.agarre = lim(p.agarre - k.castigoSalida, k.agarre[1], zona.techo)
    zona.freno = lim(zona.freno - 0.04, k.freno[1], k.freno[2])
    return 'fuera'
  end

  local ref = zona.refMin
  if ref and p.vMin < ref * k.muyLento and zona.freno > k.freno[1] then
    zona.freno = lim(zona.freno - 0.05, k.freno[1], k.freno[2])
    return 'pasado'
  end

  local nota = p.t - k.valorSalida * p.vSal
  if not zona.mejor or nota < zona.mejor then
    zona.mejor, zona.mejorAgarre, zona.fallas = nota, p.agarre, 0
  elseif nota > zona.mejor + k.tolerancia and p.agarre > zona.mejorAgarre + 0.005 then
    zona.fallas = zona.fallas + 1
    if zona.fallas >= k.fallasParaVolver then
      zona.techo, zona.agarre, zona.fallas = math.max(p.agarre - 0.01, zona.mejorAgarre), zona.mejorAgarre, 0
      return 'vuelve'
    end
    return 'duda'
  end

  local paso = k.pasoLibre
  if ref and p.vMin < ref * 0.97 then paso = lim(0.5 * ((ref / p.vMin) ^ 2 - 1), k.pasoMin, k.pasoMax) end
  zona.agarre = lim(p.agarre + paso, k.agarre[1], zona.techo)
  if p.frenoMax > 0.15 and p.frenoMax < 0.6 then zona.freno = lim(zona.freno + 0.02, k.freno[1], k.freno[2]) end
  return 'sube'
end

function M.guardar(e)
  local t = {}
  for i, z in ipairs(e) do t[i] = string.format('%.3f/%.3f/%.1f', z.mejorAgarre or z.agarre, z.freno, (z.refMin or 0) * 3.6) end
  return table.concat(t, ',')
end

function M.texto(e)
  local t = {}
  for i, z in ipairs(e) do t[i] = string.format('C%d=%.2f/%.2f/%.2f/%.2f', i, z.agarre, z.mejorAgarre or 0, z.techo, z.freno) end
  return table.concat(t, ' ')
end

function M.cargar(txt, curvas, semilla)
  local e, i = M.nuevaEscuela(curvas, semilla), 0
  for a, f, r in (txt or ''):gmatch('([%d.]+)/([%d.]+)/([%d.]+)') do
    i = i + 1
    if e[i] then
      e[i].agarre, e[i].freno = tonumber(a), tonumber(f)
      if tonumber(r) > 0 then e[i].refMin = tonumber(r) / 3.6 end
    end
  end
  return i == #curvas and e or M.nuevaEscuela(curvas, semilla)
end

return M
