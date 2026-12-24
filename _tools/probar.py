import pathlib, sys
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
    pilotos = cargar(app / "datos/pilotos.lua")
    simulador = lua.eval("loadstring")((raiz / "_tools/sim_tecnica.lua").read_text(encoding="utf-8"))
    tecnica = cargar(app / "nucleo/tecnica.lua")
    sim = simulador(tecnica, pilotos)
    txt = "pass\n\n" + f(cargar(app / "nucleo/decision.lua"), cargar(app / "datos/curvas.lua"), pilotos, sim,
                       cargar(app / "nucleo/ritmo.lua"), cargar(app / "nucleo/telemetria.lua"), tecnica,
                       cargar(app / "datos/ritmos.lua"))
except Exception as e:
    txt = f"fail: {e}"
salida.write_text(txt + "\n", encoding="utf-8")
print(txt)
sys.exit(not txt.startswith("pass"))
