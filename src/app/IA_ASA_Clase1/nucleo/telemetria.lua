local M = {}

function M.zona(curvas, pos)
  for i, c in ipairs(curvas) do if pos <= c.fin then return i end end
  return 1
end

function M.nueva() return { i = nil, n = 0, datos = {}, completa = false } end

function M.paso(m, curvas, pos, v, dt, desliz)
  local i, lista = M.zona(curvas, pos), nil
  if i ~= m.i then
    if m.i then
      local d = m.datos[m.i]
      if d then d.sale = v end
      if i ~= m.i % #curvas + 1 then m.datos = {} end
      if i == 1 and m.datos[1] and #m.datos == #curvas then lista = m.datos; m.n = m.n + 1 end
      if i == 1 then m.datos = {} end
      if i == 1 or #m.datos == i - 1 then m.datos[i] = { t = 0, max = 0, min = 999, sale = 0, desliz = 0 } end
    end
    m.i = i
  end
  local d = m.datos[i]
  if d then
    d.t = d.t + dt
    d.max = math.max(d.max, v)
    d.desliz = math.max(d.desliz, desliz or 0)
    if pos >= curvas[i].frenada and pos <= curvas[i].fin then d.min = math.min(d.min, v) end
  end
  return lista
end

function M.texto(lista)
  local t = {}
  for i, d in ipairs(lista) do t[i] = string.format('C%d=%.2f/%.0f/%.0f/%.0f/%.0f', i, d.t, d.max, d.min, d.sale, d.desliz) end
  return table.concat(t, ' ')
end

return M
