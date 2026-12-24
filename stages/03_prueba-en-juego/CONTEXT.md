# 03_prueba-en-juego - instalar, correr, anotar

Un trabajo: comprobar en Assetto Corsa lo que las pruebas sin juego no pueden ver.

## Inputs
- Working (this run): `../02_decision/output/check.md` (debe decir pass)
- Reference (every run): `../../_shared/api-csp.md`
- Reference (every run): `../../_shared/autos.md`

## Process
1. Cerrar el juego y ejecutar `INSTALAR.bat`: busca Assetto Corsa, respalda los originales y copia la versión actual.
2. Primera vez: carrera en `asa26` con 1 rival de IA, abrir la app y pulsar "Prueba guiada". El veredicto sale en la ventana.
3. Después: "IA activa" y carrera de 5 vueltas.
4. Al final: "Trail braking y contravolante" con 1 rival. La ventana debe mostrar TRAIL en C3 y C4. Si un auto gira al revés o queda frenado, desmarcar.
5. Cerrar el juego y ejecutar `TRAER-INFORME.bat`: guarda versión de CSP, tiempos de vuelta y avisos.

Desactivar otras apps que controlen la IA y la opción "New AI behavior" de CSP.

## Outputs
- `ultimo-informe.txt` -> `output/` (automático)
- `AAAA-MM-DD-prueba.md` -> `output/` (qué se probó, qué se vio, qué se decide)

## Check
Con el auto de la categoría, la mejor vuelta de la IA queda cerca de la referencia de `_shared/autos.md`. El dueño ve la carrera y decide si la mejora se queda.
