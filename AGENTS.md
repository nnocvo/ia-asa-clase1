# IA ASA Clase 1 - mod de IA competitiva para Assetto Corsa

App Lua para CSP que da decisiones de carrera a los pilotos de la IA en San Antonio (`asa26`). Sale de aquí: el zip de cada release de GitHub.
Prioridad del dueño: realista primero y, dentro de eso, que le gane limpio al jugador para que aprenda. Todo libre, sin monetizar. Licencia GPL-3.0.

## Dónde está cada cosa

| Carpeta | Qué contiene |
|---|---|
| `stages/` | el ciclo de trabajo, en orden |
| `src/app/` | la app Lua: `nucleo/` decide, `datos/` configura |
| `src/pista/` | línea de IA de la pista |
| `_shared/` | referencia estable: técnicas, ritmo, respeto, referencia a no empeorar, API, autos, código, acuerdos |
| `README.md` | portada de GitHub e instalación, para quien usa el mod |
| `INSTALAR.bat`, `TRAER-INFORME.bat`, `DESINSTALAR.bat` | instalar en el juego, recoger resultados, deshacer |
| `CHANGELOG.md`, `.github/` | notas de versión y publicación automática |
| `_templates/` | plantillas: se copian, no se parte de cero |
| `_tools/` | scripts: probar, empaquetar, revisar enlaces |

## A dónde ir

| Si | Ve a | Termina en |
|---|---|---|
| cambian la pista, la línea o los autos | [01_datos](stages/01_datos/CONTEXT.md) | su revisión |
| hay que cambiar cómo piensa la IA | [02_decision](stages/02_decision/CONTEXT.md) | `check.md` dice pass |
| hay que probar o ajustar en el juego | [03_prueba-en-juego](stages/03_prueba-en-juego/CONTEXT.md) | el dueño aprueba |
| hay que publicar una versión | [04_release](stages/04_release/CONTEXT.md) | release con changelog corto y completo |
| preguntan por el estado o lo que sigue | [CONTEXT.md](CONTEXT.md) | informar |

## La regla

Nada pasa a la etapa siguiente sin aprobar la revisión de la anterior. Única excepción: una versión de prueba se publica en `04` antes de probarla en `03`. Carga solo lo que pide el contrato de la etapa.
El código va sin comentarios: ver [codigo](_shared/codigo.md).
