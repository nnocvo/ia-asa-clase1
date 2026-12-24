# IA ASA Clase 1 - mod de IA competitiva para Assetto Corsa

App Lua para CSP que da decisiones de carrera a los pilotos de la IA en San Antonio (`asa26`). Sale de aquí: `dist/IA_ASA_Clase1.zip`.
Prioridad del dueño: competitivo primero, realista después. Todo libre, sin monetizar. Local hasta el primer release.

## Dónde está cada cosa

| Carpeta | Qué contiene |
|---|---|
| `stages/` | el ciclo de trabajo, en orden |
| `src/app/` | la app Lua: `nucleo/` decide, `datos/` configura |
| `src/pista/` | parche de la pista: línea de IA y permisos |
| `_shared/` | referencia estable: técnicas, API, autos, acuerdos |
| `README.md` | portada de GitHub e instalación, para quien usa el mod |
| `INSTALAR.bat`, `TRAER-INFORME.bat`, `DESINSTALAR.bat` | instalar en el juego, recoger resultados, deshacer |
| `_tools/` | scripts: probar, empaquetar, revisar enlaces |

## A dónde ir

| Si | Ve a | Termina en |
|---|---|---|
| cambian la pista, la línea o los autos | [01_datos](stages/01_datos/CONTEXT.md) | su revisión |
| hay que cambiar cómo piensa la IA | [02_decision](stages/02_decision/CONTEXT.md) | `check.md` dice pass |
| hay que probar o ajustar en el juego | [03_prueba-en-juego](stages/03_prueba-en-juego/CONTEXT.md) | el dueño aprueba |
| preguntan por el estado o lo que sigue | [CONTEXT.md](CONTEXT.md) | informar |

## La regla

Nada pasa a la etapa siguiente sin aprobar la revisión de la anterior. Carga solo lo que pide el contrato de la etapa.
