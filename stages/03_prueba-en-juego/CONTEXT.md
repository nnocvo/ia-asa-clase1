# 03_prueba-en-juego - instalar, correr, anotar

Un trabajo: comprobar en Assetto Corsa lo que las pruebas sin juego no pueden ver.

## Inputs
- Working (this run): `../02_decision/output/check.md` (debe decir pass)
- Reference (every run): `../../_shared/api-csp.md`
- Reference (every run): `../../_shared/ritmo.md`

## Process
0. Prueba el hermano del dueño, en su PC y con el zip de [Releases](https://github.com/nnocvo/ia-asa-clase1/releases). Por eso cada versión de prueba se publica primero en `04_release` y después vuelve aquí.
1. Cerrar el juego, descomprimir el zip y ejecutar `INSTALAR.bat`: busca Assetto Corsa, respalda los originales y copia esa versión.
2. Primera vez: carrera en `asa26` con 1 rival de IA, abrir la app y pulsar "Prueba guiada". El veredicto sale en la ventana.
3. "IA activa", carrera de 10 vueltas, todos con el mismo auto. El jugador da al menos 3 vueltas limpias: son la referencia. "Trail braking y contravolante" va apagado hasta cumplir el paso 2 de las metas.
4. Cerrar el juego y ejecutar `TRAER-INFORME.bat` de la misma carpeta descomprimida. El dueño copia ese `ultimo-informe.txt` al `output/` de esta etapa.
5. Ejecutar `python _tools/analizar.py`: dice en qué curva se pierde el tiempo y por qué.
6. Repetir la carrera: el ritmo aprendido queda guardado en ese PC y debe mejorar.

Desactivar otras apps que controlen la IA y la opción "New AI behavior" de CSP.

## Outputs
- `ultimo-informe.txt` y `analisis.md` -> `output/` (automáticos, no se suben a Git)
- `AAAA-MM-DD-prueba.md` -> `output/` (qué se probó, qué se vio, qué se decide)

## Check
Se cumple el paso vigente de las metas de `_shared/ritmo.md`. El dueño ve la carrera y decide si la mejora se queda.
