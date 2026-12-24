local M = {}

M.cfg = {
  deslizBajo = 6.5, deslizAlto = 9.0,
  frenoFlojo = 0.75,
  subeAgarre = 0.06, bajaAgarre = 0.025, castigoSalida = 0.06,
  subeFreno = 0.035, bajaFreno = 0.03,
  agarre = { 0.85, 1.80 }, freno = { 0.70, 1.35 },
}

local function lim(x, a, b) return x < a and a or x > b and b or x end

function M.nuevaEscuela(n)
  local e = {}
  for i = 1, n do e[i] = { agarre = 1.0, freno = 0.95, techo = M.cfg.agarre[2], pasadas = 0 } end
  return e
end

function M.nuevaPasada(zona)
  return { agarre = zona.agarre, freno = zona.freno, desliz = 0, deslizFreno = 0, frenoMax = 0, fuera = false, libre = true, suave = 0, muestras = 0 }
end

function M.muestra(p, m)
  p.suave = p.suave + (math.abs(m.desliz) - p.suave) * 0.4
  if m.freno > 0.1 then p.deslizFreno = math.max(p.deslizFreno, p.suave) else p.desliz = math.max(p.desliz, p.suave) end
  p.frenoMax = math.max(p.frenoMax, m.freno)
  p.fuera = p.fuera or m.fuera
  p.libre = p.libre and m.libre
  p.muestras = p.muestras + 1
end

function M.cerrar(zona, p)
  local k = M.cfg
  if not p.libre or p.muestras < 5 then return 'con trafico' end
  if math.abs(p.agarre - zona.agarre) > 0.012 then return 'dato viejo' end
  zona.pasadas = zona.pasadas + 1
  if p.fuera then
    zona.techo = math.max(zona.agarre - 0.015, 0.9)
    zona.agarre = lim(zona.agarre - k.castigoSalida, k.agarre[1], k.agarre[2])
    zona.freno = lim(zona.freno - k.bajaFreno, k.freno[1], k.freno[2])
    return 'se salio'
  end
  if p.desliz > k.deslizAlto then
    zona.agarre = lim(zona.agarre - k.bajaAgarre, k.agarre[1], k.agarre[2])
  elseif p.desliz < k.deslizBajo then
    zona.agarre = lim(zona.agarre + lim(k.subeAgarre * (k.deslizBajo - p.desliz) / 3, 0.01, k.subeAgarre), k.agarre[1], zona.techo)
  end
  if p.deslizFreno > k.deslizAlto then
    zona.freno = lim(zona.freno - k.bajaFreno, k.freno[1], k.freno[2])
  elseif p.frenoMax > 0.15 and p.frenoMax < k.frenoFlojo then
    zona.freno = lim(zona.freno + k.subeFreno, k.freno[1], k.freno[2])
  end
  return 'aprendio'
end

function M.guardar(e)
  local t = {}
  for i, z in ipairs(e) do t[i] = string.format('%.3f/%.3f/%.3f', z.agarre, z.freno, z.techo) end
  return table.concat(t, ',')
end

function M.cargar(txt, n)
  local e, i = M.nuevaEscuela(n), 0
  for a, f, t in (txt or ''):gmatch('([%d.]+)/([%d.]+)/([%d.]+)') do
    i = i + 1
    if e[i] then e[i].agarre, e[i].freno, e[i].techo = tonumber(a), tonumber(f), tonumber(t) end
  end
  return i == n and e or M.nuevaEscuela(n)
end

return M
