"""Crea en dist/ el zip del release, con instalador, y las notas de la versión."""
import pathlib, re, sys, zipfile

raiz = pathlib.Path(__file__).resolve().parent.parent
manifiesto = (raiz / "src/app/IA_ASA_Clase1/manifest.ini").read_text(encoding="utf-8")
version = re.search(r"^VERSION\s*=\s*(\S+)", manifiesto, re.M)[1]
if len(sys.argv) > 1 and sys.argv[1] != f"v{version}":
    sys.exit(f"La etiqueta {sys.argv[1]} no coincide con la versión {version} de manifest.ini")

cambios = (raiz / "CHANGELOG.md").read_text(encoding="utf-8")
versiones = re.findall(r"^## (\d+\.\d+\.\d+)\b", cambios, re.M)
if version not in versiones:
    sys.exit(f"Falta la versión {version} en CHANGELOG.md")
seccion = re.split(r"^## ", cambios, flags=re.M)[versiones.index(version) + 1]
partes = re.search(r"^### Resumen\n(.*?)^### Completo\n(.*)", seccion, re.M | re.S)
if not partes:
    sys.exit(f"La versión {version} necesita los apartados '### Resumen' y '### Completo'")
resumen, completo = (p.strip() for p in partes.groups())
puntos = len(re.findall(r"^- ", resumen, re.M))
if not 1 <= puntos <= 5 or not re.search(r"^- ", completo, re.M) or "{" in resumen + completo:
    sys.exit("El resumen lleva de 1 a 5 puntos, el completo al menos uno, y no puede quedar texto de la plantilla")

# La versión anterior es la siguiente en el archivo: va de la más nueva a la más antigua
repo = "https://github.com/nnocvo/ia-asa-clase1"
i = versiones.index(version) + 1
codigo = f"{repo}/compare/v{versiones[i]}...v{version}" if i < len(versiones) else f"{repo}/commits/v{version}"
notas = f"""## Lo principal

{resumen}

<details>
<summary><b>Changelog completo</b></summary>

{completo}

</details>

## Instalar

Requiere Assetto Corsa, Custom Shaders Patch y la pista `asa26`, que no viene incluida. Descarga el zip `IA_ASA_Clase1_v{version}.zip`, descomprímelo y abre `INSTALAR.bat` con el juego cerrado.

**Todos los cambios en el código:** {codigo}
"""

(raiz / "dist").mkdir(exist_ok=True)
(raiz / "dist/notas.md").write_text(notas, encoding="utf-8")
fijos = ["INSTALAR.bat", "DESINSTALAR.bat", "TRAER-INFORME.bat", "README.md", "CHANGELOG.md", "LICENSE",
         "_tools/instalador.ps1", "stages/01_datos/output/mapa.png", "stages/03_prueba-en-juego/output/.gitkeep"]
destino = raiz / f"dist/IA_ASA_Clase1_v{version}.zip"
with zipfile.ZipFile(destino, "w", zipfile.ZIP_DEFLATED) as z:
    for f in [raiz / x for x in fijos] + sorted(p for p in (raiz / "src").rglob("*") if p.is_file()):
        z.write(f, f"IA_ASA_Clase1/{f.relative_to(raiz).as_posix()}")
print(destino.name)
