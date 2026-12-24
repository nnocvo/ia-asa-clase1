# 02_decision - cómo piensa cada piloto

Un trabajo: cambiar el árbol de decisiones sin romper sus garantías.

## Inputs
- Working (this run): `../../src/app/IA_ASA_Clase1/nucleo/decision.lua`
- Working (this run): `../../src/app/IA_ASA_Clase1/nucleo/tecnica.lua` (solo si se toca el pilotaje)
- Working (this run): `../../src/app/IA_ASA_Clase1/nucleo/ritmo.lua` (solo si se toca la velocidad)
- Working (this run): `../../src/app/IA_ASA_Clase1/nucleo/respeto.lua` y `../../src/app/IA_ASA_Clase1/datos/perfiles.lua` (solo si se toca la convivencia, junto con `../../_shared/respeto.md`)
- Working (this run): `../../src/app/IA_ASA_Clase1/datos/pilotos.lua`
- Reference (every run): `../../_shared/codigo.md`
- Reference (every run): `../../_shared/tecnicas.md`
- Reference (every run): `../../_shared/ritmo.md`

No cargar: la app completa, `src/pista/`, salidas de otras etapas.

## Process
1. Si es un ajuste de carácter, tocar solo `pilotos.lua`. Si es táctica, tocar `decision.lua`; si es pilotaje, `tecnica.lua`.
2. Agregar un caso en `_tools/pruebas.lua` por cada comportamiento nuevo.
3. Ejecutar `python _tools/probar.py`.

Los archivos de `nucleo/` no pueden llamar a `ac` ni a `physics`: así se prueba sin abrir el juego.

## Outputs
- `check.md` -> `output/`

## Check
`_tools/probar.py` escribe `output/check.md`; la primera línea debe ser `pass`.
