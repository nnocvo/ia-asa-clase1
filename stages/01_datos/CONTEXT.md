# 01_datos - pista, línea y autos

Un trabajo: entregar datos medidos que la decisión pueda usar.

## Inputs
- Working (this run): `output/pista.md`
- Working (this run): `../03_prueba-en-juego/output/` (último informe analizado)
- Reference (every run): `../../_shared/autos.md`
- Reference (every run): `../../_shared/ritmo.md`

No cargar: `_shared/tecnicas.md`, `ultimo-informe.txt` completo, el código de `nucleo/`, archivos `.kn5`.

## Process
1. Si falta un dato, detenerse y decir cuál.
2. Actualizar `output/pista.md`; lo medido y lo supuesto van separados.
3. Pasar lo aprendido en la última prueba a `src/app/IA_ASA_Clase1/datos/ritmos.lua`, según `_shared/ritmo.md`.
4. Reflejar los cambios en `src/app/IA_ASA_Clase1/datos/curvas.lua` y, si cambia la línea, en `src/pista/ai/fast_lane.ai`.

## Outputs
- `pista.md`, `mapa.png` -> `output/`

## Check
El dueño compara el mapa y la tabla de curvas con la pista real y confirma dónde se adelanta.
