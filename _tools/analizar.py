import collections, pathlib, re, statistics, sys

raiz = pathlib.Path(__file__).resolve().parent.parent
sal = raiz / "stages/03_prueba-en-juego/output"
txt = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else sal / "ultimo-informe.txt").read_text(encoding="utf-8-sig", errors="replace")
seg = lambda t: f"{int(t // 60)}:{t % 60:06.3f}"
o = ["# Análisis de la última prueba - generado por _tools/analizar.py", ""]

vueltas, nombre = collections.defaultdict(list), {}
for a, p, n, t in re.findall(r"vuelta auto=(\d+) piloto=(\S+) n=(\d+) tiempo=([\d.]+)", txt):
    vueltas[int(a)].append((int(n), float(t))); nombre[int(a)] = p
if not vueltas:
    sys.exit("El informe no trae vueltas")
mejor = {a: min(t for n, t in v if n > 1) if len(v) > 1 else None for a, v in vueltas.items()}
o += ["| Auto | Piloto | Vueltas | Mejor (sin la largada) |", "|---|---|---|---|"]
for a in sorted(vueltas, key=lambda a: mejor[a] or 999):
    o.append(f"| {a} | {nombre[a]} | {len(vueltas[a])} | {seg(mejor[a]) if mejor[a] else 'no completó una vuelta lanzada'} |")
ias = [t for a, t in mejor.items() if t and nombre[a] != "jugador"]
jug = [t for a, t in mejor.items() if t and nombre[a] == "jugador"]
if ias and jug:
    o += ["", f"**Diferencia mejor IA contra jugador: {min(ias) - min(jug):+.2f} s por vuelta.**"]

tramos = collections.defaultdict(list)
for a, q, resto in re.findall(r"tramos auto=(\d+) quien=(\S+) n=\d+ (C1=.*)", txt):
    tramos[q == "jugador"].append([tuple(float(v or 0) for v in x) for x in re.findall(r"C\d=([\d.]+)/([\d.]+)/([\d.]+)/([\d.]+)(?:/([\d.]+))?", resto)])
if tramos[True] and tramos[False]:
    tipica = statistics.median(t for a, v in vueltas.items() if nombre[a] != "jugador" for _, t in v[-3:])
    j, i = (min(tramos[k], key=lambda l: sum(x[0] for x in l)) for k in (True, False))
    o += ["", "## Dónde se pierde el tiempo (mejor vuelta de cada uno)", "",
          f"Mediana de las IA en sus últimas 3 vueltas: {seg(tipica)}", "",
          "| Tramo | Pierde (s) | Mínima IA / jugador | Punta IA / jugador | Salida IA / jugador | Desliz IA / jugador | Lectura |", "|---|---|---|---|---|---|---|"]
    for n, (x, y) in enumerate(zip(i, j), 1):
        d = x[0] - y[0]
        causa = "bien" if d < .1 else "pasa lento por la curva: falta agarre creído" if x[2] < y[2] - 3 else \
            "sale lento: gas tarde o línea" if x[3] < y[3] - 3 else "frena temprano" if x[1] < y[1] - 3 else "línea o tráfico"
        o.append(f"| C{n} | {d:+.2f} | {x[2]:.0f} / {y[2]:.0f} | {x[1]:.0f} / {y[1]:.0f} | {x[3]:.0f} / {y[3]:.0f} | {x[4]:.0f} / {y[4]:.0f} | {causa} |")
else:
    o += ["", "Sin datos por curva: hacen falta al menos 2 vueltas seguidas de la IA y del jugador con la versión 0.2.0 o posterior."]
trazas = {}
for q, tt, i, puntos in re.findall(r"traza quien=(\S+) auto=\d+ t=([\d.]+) (\d+) (\S+)", txt):
    if q not in trazas or trazas[q][0] != tt:
        trazas[q] = (tt, {})
    for k, d in enumerate(puntos.split(";")):
        if d != "-":
            trazas[q][1][int(i) + k] = tuple(map(float, d.split(",")))
if trazas:
    curvas = [(n, float(a), float(b)) for n, a, b in re.findall(r"nombre = '(C\d)'.*?frenada = ([\d.]+).*? fin = ([\d.]+)", (raiz / "src/app/IA_ASA_Clase1/datos/curvas.lua").read_text(encoding="utf-8"))]
    o += ["", "## Pedales en cada curva (mejor vuelta)", "", "| Curva | Quién | Los dos pedales | Freno con gas | Solo gas | Solo freno | Ninguno |", "|---|---|---|---|---|---|---|"]
    for n, a, b in curvas:
        for q, (tt, d) in sorted(trazas.items(), reverse=True):
            z = [d[i] for i in range(int(a * 400) + 1, int(b * 400) + 2) if i in d]
            if z:
                dos = [x for x in z if x[3] > 5 and x[4] > 1]
                pct = lambda f: f"{100 * sum(map(f, z)) / len(z):.0f} %"
                o.append(f"| {n} | {q} | {pct(lambda x: x[3] > 5 and x[4] > 1)} | {statistics.mean(x[4] for x in dos) if dos else 0:.0f} % | {pct(lambda x: x[3] > 5 and x[4] <= 1)} | {pct(lambda x: x[3] <= 5 and x[4] > 1)} | {pct(lambda x: x[3] <= 5 and x[4] <= 1)} |")
    o += ["", "## Velocidad en la recta principal (km/h, gas %)", "", "| Posición | " + " | ".join(sorted(trazas, reverse=True)) + " |", "|---|" + "---|" * len(trazas)]
    for i in list(range(365, 401, 5)) + list(range(1, 41, 5)):
        o.append(f"| {(i - 1) / 400:.3f} | " + " | ".join(f"{d[i][2]:.0f} ({d[i][3]:.0f})" if i in d else "-" for q, (tt, d) in sorted(trazas.items(), reverse=True)) + " |")
for t, pat in (("Conducta (% del tiempo en cada estado | resultado de cada curva)", r"conducta auto=.*"), ("Ritmo aprendido", r"ritmo modelo=.*"), ("Autos detenidos", r"detenido auto=.*"), ("Avisos", r"(?:Campo no disponible|physics\.\w+ falló|No se pu\S+|Técnica avanzada apagada).*")):
    l = re.findall(pat, txt)
    if l:
        o += ["", f"## {t}", ""] + [f"- {x.strip()}" for x in (l[-3:] if t == "Ritmo aprendido" else l[-14:])]
(sal / "analisis.md").write_text("\n".join(o) + "\n", encoding="utf-8")
print("\n".join(o))
