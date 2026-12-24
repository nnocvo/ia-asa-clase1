# 04_release - publicar una versión

Un trabajo: publicar un release con changelog corto y completo. Obligatorio en cada versión.

Orden: las versiones de prueba salen antes de `03_prueba-en-juego`, porque quien prueba las descarga desde aquí. Una versión estable solo sale después de aprobar esa etapa.

## Inputs
- Working (this run): `../../CHANGELOG.md`
- Working (this run): `../../src/app/IA_ASA_Clase1/manifest.ini`
- Working (this run): `../03_prueba-en-juego/output/` (qué se probó desde la versión anterior)
- Reference (every run): `../../_templates/version-changelog.md`

No cargar: el código de la app, `_shared/`. Los cambios se sacan de `git log ETIQUETA_ANTERIOR..HEAD --oneline`.

## Process
1. Elegir el número: arreglos suben Z (0.1.1), funciones nuevas suben Y (0.2.0). Ponerlo en `manifest.ini`.
2. Copiar la plantilla al inicio de las versiones de `CHANGELOG.md` y borrar los apartados vacíos.
3. **Resumen:** de 1 a 5 puntos, en palabras de quien juega, sin nombres de archivos internos.
4. **Completo:** todo lo que cambió, agrupado, con los problemas conocidos dichos de frente.
5. Ejecutar `python _tools/empaquetar.py vX.Y.Z`. Se niega si falta un changelog o no calza la versión.
6. El dueño sube el commit y después la etiqueta:
   `git push origin main`, `git tag vX.Y.Z`, `git push origin vX.Y.Z`

## Outputs
- Release en GitHub: lo crea `.github/workflows/release.yml` con el resumen a la vista, el completo desplegable y el enlace al código
- `dist/`: copia local del zip y de las notas. No va en `output/` porque se regenera y no se sube a Git

Una versión publicada no se reemplaza: si algo sale mal, se publica la siguiente.

## Check
GitHub Actions termina en verde y el dueño abre el release y confirma que están el zip, el resumen y el changelog completo.
