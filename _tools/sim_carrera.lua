local M, curvas, pilotos, respeto, perfiles = ...
local Lg, lados = curvas.largo, { izq = 4, der = 4 }

return function(modo, semilla, ritmoJugador, segundos)
  math.randomseed(semilla * 17)
  local cs = {}
  local r = { roces = 0, rocesJugador = 0, golpes = 0, golpesJugador = 0, trompos = 0, trabados = 0, fuertesJugador = 0, pasan = 0, pasado = 0, pegado = 0, siguiendo = 0 }
  local humano = semilla % 3 * 2 + 1
  for i = 0, 7 do
    local h = i == humano
    cs[i] = { x = -i * (8 + semilla % 4), v = 25, vLat = 0, a = 0, lat = i % 2 * 2 - 1, mem = M.nuevaMemoria(i + 1 + semilla * 8), p = pilotos[(i + semilla) % #pilotos + 1], humano = h,
      real = respeto.nuevoPerfil(h and perfiles.jugador or perfiles.ia), perfil = respeto.nuevoPerfil(h and perfiles.jugador or perfiles.ia),
      ritmo = h and ritmoJugador or 1 - .004 * ((i + semilla) % 8), tocado = -9, antes = 0, plan = {}, rmem = {} }
  end
  local h, t, paso = .05, 0, 0
  while t < segundos do
    t, paso = t + h, paso + 1
    local decide = paso % 2 == 1
    for i = 0, 7 do
      local c = cs[i]
      local pos = (c.x / Lg) % 1
      local cu, ic = curvas[1], 1
      for q, z in ipairs(curvas) do if pos <= z.fin then cu, ic = z, q; break end end
      if c.ic ~= ic then
        c.ic = ic
        if c.humano then
          c.antes = math.random() < .06 and 22 or (math.random() + math.random() - 1) * 14
          c.linea = (math.random() - .5) * 1.6
        else c.antes = (math.random() - .5) * 5 end
      end
      local tope = math.min(respeto.velocidad(c.real, pos), c.antes > 0 and respeto.velocidad(c.real, pos + c.antes / Lg) or 99) * c.ritmo
      if decide then
        if modo then respeto.observar(c.perfil, curvas, pos, c.v, c.lat) end
        if c.humano then c.plan = { lat = (c.linea or 0) / 4, gas = 1, freno = 1, frena = 0 }
          for j = 0, 7 do
            local dx, dy = cs[j].x - c.x, cs[j].lat - c.lat
            if j ~= i and math.abs(dx) < 3.5 and math.abs(dy) > 1.3 then c.plan.lat = c.lat / 4 end
            if j ~= i and dx > 3 and dx < 5 + math.max(c.v - cs[j].v, 0) * 1.2 and math.abs(dy) < 1.8 then c.plan.gas = 0; if dx < 5 + (c.v - cs[j].v) * .6 then c.plan.frena = 1 end end
          end
        else
          local s = { gapDel = 99, gapTras = 99, cierreDel = 0, cierreTras = 0, latDel = 0, latTras = 0, distDel = 999, idDel = -1, lat = c.lat / 4,
            ocupadoIzq = false, ocupadoDer = false, banderaAzul = false, tCarrera = t, vueltasRestantes = 9 }
          local vecinos = {}
          for j = 0, 7 do
            if j ~= i then
              local o = cs[j]
              local d = o.x - c.x
              if d > -30 and d < 60 then
                vecinos[#vecinos + 1] = { d = d, lat = o.lat, v = o.v, a = o.a, vLat = o.vLat, pos = (o.x / Lg) % 1, perfil = o.perfil }
                if math.abs(d) < 5 and math.abs(o.lat - c.lat) > 1.1 then if o.lat < c.lat then s.ocupadoIzq = true else s.ocupadoDer = true end end
                if d > 0 and d < s.distDel then s.distDel, s.gapDel, s.idDel, s.cierreDel, s.latDel = d, math.max(d - 4, 0) / math.max(c.v, .1), j, c.v - o.v, o.lat / 4 end
                if d < 0 and math.max(-d - 4, 0) / math.max(o.v, .1) < s.gapTras then s.gapTras, s.cierreTras, s.latTras = math.max(-d - 4, 0) / math.max(o.v, .1), o.v - c.v, o.lat / 4 end
              end
            end
          end
          s.enCurva = pos >= cu.frenada and pos <= cu.fin
          s.tFrenada = s.enCurva and 0 or ((cu.frenada - pos) % 1) * Lg / math.max(c.v, .1)
          s.carrilLargada = i % 2 == 0 and -.25 or .25
          local o = M.decidir(s, c.p, c.mem, cu, ic, h * 2)
          if modo then respeto.aplicar(o, { lat = c.lat, v = c.v, pos = pos, perfil = c.perfil, largada = t < M.cfg.tLargada }, vecinos, lados, curvas, c.rmem) end
          c.plan = o
          if s.idDel == humano and s.gapDel < 1.5 then r.siguiendo = r.siguiendo + h * 2; if s.gapDel < .45 then r.pegado = r.pegado + h * 2 end end
        end
      end
      local o = c.plan
      if t < (c.trompo or 0) then o = { lat = c.lat / 4, gas = 0, freno = 1, frena = 1 } end
      local a = c.v > tope and -9 or o.gas > .02 and math.min(75 / c.v, 4) * o.gas - .00044 * c.v ^ 2 or -1.8
      if c.v < 3 and o.gas < .3 then a = -1.8 end
      if (o.frena or 0) > 0 then a = math.min(a, -4.5) end
      c.nv = math.max(math.min(c.v + a * h, math.max(tope, c.v - 9 * h)), 0)
      c.quieto = c.v < 2 and (c.quieto or 0) + h or 0
      if c.quieto > 12 and not c.trabado then c.trabado = true; r.trabados = r.trabados + 1 end
      c.nl = math.max(-2, math.min(2, ((o.lat or c.lat / 4) * 4 - c.lat) / h)) * math.min(c.v / 3, 1)
    end
    for i = 0, 7 do
      local c = cs[i]
      c.a, c.vLat = .6 * c.a + .4 * (c.nv - c.v) / h, c.nl
      c.v, c.lat = c.nv, c.lat + c.nl * h
      c.x = c.x + c.v * h
    end
    for i = 0, 6 do for j = i + 1, 7 do
      local tr, de = cs[i], cs[j]
      if tr.x > de.x then tr, de = de, tr end
      local dx, dy = de.x - tr.x, de.lat - tr.lat
      if dx < 3.9 and math.abs(dy) < 1.85 then
        local jugador, lado = tr.humano or de.humano, dx < 2.2
        if t - math.max(tr.tocado, de.tocado) > 2 then
          if lado then r.roces = r.roces + 1; if jugador then r.rocesJugador = r.rocesJugador + 1 end
          else
            r.golpes = r.golpes + 1
            if tr.v - de.v > 3.5 then local x = math.random() < .5 and tr or de; x.trompo = t + 5; r.trompos = r.trompos + 1 end
            if jugador then r.golpesJugador = r.golpesJugador + 1 end
            if de.humano and tr.v - de.v > 1.4 then r.fuertesJugador = r.fuertesJugador + 1 end
          end
        end
        tr.tocado, de.tocado = t, t
        if lado then
          local e = (1.86 - math.abs(dy)) / 2 * (dy >= 0 and 1 or -1)
          tr.lat, de.lat = tr.lat - e, de.lat + e
        else tr.v = math.max(math.min(tr.v, de.v) - 1, 0); tr.x = de.x - 3.95 end
      end
    end end
    for i = 0, 7 do
      if i ~= humano then
        local delante = cs[i].x > cs[humano].x
        if cs[i].delante == false and delante then r.pasan = r.pasan + 1 elseif cs[i].delante and not delante then r.pasado = r.pasado + 1 end
        cs[i].delante = delante
      end
    end
  end
  r.lider, r.media, r.jugador = 0, 0, cs[humano].x
  for i = 0, 7 do if i ~= humano then r.lider = math.max(r.lider, cs[i].x); r.media = r.media + cs[i].x / 7 end end
  return r
end
