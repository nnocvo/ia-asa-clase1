"""Crea en dist/ el zip para Content Manager y el zip con instalador de doble clic."""
import pathlib, zipfile

raiz = pathlib.Path(__file__).resolve().parent.parent
(raiz / "dist").mkdir(exist_ok=True)
with zipfile.ZipFile(raiz / "dist/IA_ASA_Clase1.zip", "w", zipfile.ZIP_DEFLATED) as z:
    for origen, destino in (("src/app", "apps/lua"), ("src/pista", "content/tracks/asa26")):
        for f in sorted((raiz / origen).rglob("*")):
            if f.is_file():
                z.write(f, f"{destino}/{f.relative_to(raiz / origen).as_posix()}")
    print("\n".join(z.namelist()))

with zipfile.ZipFile(raiz / "dist/IA_ASA_Clase1_instalador.zip", "w", zipfile.ZIP_DEFLATED) as z:
    fijos = ["INSTALAR.bat", "DESINSTALAR.bat", "TRAER-INFORME.bat", "README.md", "_tools/instalador.ps1"]
    for f in [raiz / x for x in fijos] + sorted((raiz / "src").rglob("*")) + [raiz / "stages/03_prueba-en-juego/output/.gitkeep", raiz / "stages/01_datos/output/mapa.png"]:
        if f.is_file():
            z.write(f, f"IA_ASA_Clase1/{f.relative_to(raiz).as_posix()}")
