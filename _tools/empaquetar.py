"""Crea en dist/ el zip del release, con instalador, y las notas de la versión."""
import pathlib, re, sys, zipfile

raiz = pathlib.Path(__file__).resolve().parent.parent
manifiesto = (raiz / "src/app/IA_ASA_Clase1/manifest.ini").read_text(encoding="utf-8")
version = re.search(r"^VERSION\s*=\s*(\S+)", manifiesto, re.M)[1]
if len(sys.argv) > 1 and sys.argv[1] != f"v{version}":
    sys.exit(f"La etiqueta {sys.argv[1]} no coincide con la versión {version} de manifest.ini")

cambios = (raiz / "CHANGELOG.md").read_text(encoding="utf-8")
notas = re.search(rf"^## {re.escape(version)}\b.*?\n(.*?)(?=^## |\Z)", cambios, re.M | re.S)
if not notas:
    sys.exit(f"Falta la versión {version} en CHANGELOG.md")

(raiz / "dist").mkdir(exist_ok=True)
(raiz / "dist/notas.md").write_text(notas[1].strip() + "\n", encoding="utf-8")
fijos = ["INSTALAR.bat", "DESINSTALAR.bat", "TRAER-INFORME.bat", "README.md", "CHANGELOG.md", "LICENSE",
         "_tools/instalador.ps1", "stages/01_datos/output/mapa.png", "stages/03_prueba-en-juego/output/.gitkeep"]
destino = raiz / f"dist/IA_ASA_Clase1_v{version}.zip"
with zipfile.ZipFile(destino, "w", zipfile.ZIP_DEFLATED) as z:
    for f in [raiz / x for x in fijos] + sorted(p for p in (raiz / "src").rglob("*") if p.is_file()):
        z.write(f, f"IA_ASA_Clase1/{f.relative_to(raiz).as_posix()}")
print(destino.name)
