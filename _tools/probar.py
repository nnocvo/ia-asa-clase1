import json, pathlib, sys
from sin_comentarios import revisar
try:
    from lupa.luajit21 import LuaRuntime
except ImportError:
    from lupa.lua51 import LuaRuntime

sys.stdout.reconfigure(encoding="utf-8")
raiz = pathlib.Path(__file__).resolve().parent.parent
app = raiz / "src/app/IA_ASA_Clase1"
lua = LuaRuntime()
cargar = lambda p: lua.execute(p.read_text(encoding="utf-8"))
salida = raiz / "stages/02_decision/output/check.md"
try:
    sobran = revisar()
    if sobran:
        raise ValueError("comentarios en el código: " + ", ".join(sobran))
    lua.eval("loadstring")((app / "IA_ASA_Clase1.lua").read_text(encoding="utf-8")) or sys.exit("error de sintaxis en la app")
    f = lua.eval("loadstring")((raiz / "_tools/pruebas.lua").read_text(encoding="utf-8"))
    fabrica = cargar(app / "datos/ritmos.lua")
    ref = json.loads((raiz / "_shared/referencia.json").read_text(encoding="utf-8"))
    actual = [[z.agarre, z.freno] for z in fabrica[ref["auto"]].values()]
    if actual != ref["ritmo"]:
        raise ValueError("el ritmo de fábrica cambió sin actualizar _shared/referencia.json")
    pilotos = cargar(app / "datos/pilotos.lua")
    simulador = lua.eval("loadstring")((raiz / "_tools/sim_tecnica.lua").read_text(encoding="utf-8"))
    tecnica = cargar(app / "nucleo/tecnica.lua")
    sim = simulador(tecnica, pilotos)
    respeto, perfiles, curvas = (cargar(app / p) for p in ("nucleo/respeto.lua", "datos/perfiles.lua", "datos/curvas.lua"))
    decision = cargar(app / "nucleo/decision.lua")
    carrera = lua.eval("loadstring")((raiz / "_tools/sim_carrera.lua").read_text(encoding="utf-8"))(decision, curvas, pilotos, respeto, perfiles)
    txt = "pass\n\n" + f(decision, curvas, pilotos, sim,
                       cargar(app / "nucleo/ritmo.lua"), cargar(app / "nucleo/telemetria.lua"), tecnica,
                       fabrica, respeto, perfiles, carrera)
except Exception as e:
    txt = f"fail: {e}"
salida.write_text(txt + "\n", encoding="utf-8")
print(txt)
sys.exit(not txt.startswith("pass"))
