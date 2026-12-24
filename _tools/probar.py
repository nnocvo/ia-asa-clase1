"""Prueba el núcleo de decisiones sin abrir el juego. Requiere: pip install lupa"""
import pathlib, sys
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
    lua.eval("loadstring")((app / "IA_ASA_Clase1.lua").read_text(encoding="utf-8")) or sys.exit("error de sintaxis en la app")
    f = lua.eval("loadstring")((raiz / "_tools/pruebas.lua").read_text(encoding="utf-8"))
    pilotos = cargar(app / "datos/pilotos.lua")
    simulador = lua.eval("loadstring")((raiz / "_tools/sim_tecnica.lua").read_text(encoding="utf-8"))
    sim = simulador(cargar(app / "nucleo/tecnica.lua"), pilotos)
    txt = "pass\n\n" + f(cargar(app / "nucleo/decision.lua"), cargar(app / "datos/curvas.lua"), pilotos, sim)
except Exception as e:
    txt = f"fail: {e}"
salida.write_text(txt + "\n", encoding="utf-8")
print(txt)
sys.exit(not txt.startswith("pass"))
