# Acuerdos - decisiones del proyecto y su motivo

- La IA del juego conduce; la app decide táctica. Motivo: reemplazar la conducción completa es mucho más frágil.
- Un solo circuito: `asa26`. Motivo: permite anotar cada curva a mano.
- Pilotos ficticios por personalidad, sin nombres reales.
- No se copia código de otros mods. Full Send AI es GPL-3.0: licencia compatible con la nuestra; si algún día se copia algo, dar crédito.
- La pista es una conversión de rFactor acreditada a MrO Tracks y no se distribuye. El instalador edita el `surfaces.ini` del usuario; `fast_lane.ai` es una línea propia, calculada midiendo la malla. Conviene avisar igual al autor.

- Repositorio propio, fuera de la carpeta del juego. Público desde el 24-12-2026; `README.md` es la portada con la instalación.
- Trail braking y contravolante son opcionales y nacen apagados. Motivo: dependen de una función que ha dado problemas en algunas versiones de CSP.

- Licencia: GPL-3.0, elegida por el dueño el 24-12-2026.
- Los releases los publica GitHub Actions al subir una etiqueta `v*`, como prerelease hasta validar en el juego.
- Todo release lleva changelog corto y completo, pedido por el dueño. `_tools/empaquetar.py` lo exige y GitHub no publica sin ellos. Pasos en `stages/04_release/`.
- Primero release, después prueba: quien prueba es el hermano del dueño, en otro PC, y descarga cada versión desde GitHub. Las versiones sin probar salen como prerelease.
- Código sin comentarios, pedido por el dueño. Reglas en `_shared/codigo.md`; las pruebas lo exigen.
- La IA debe ser un reto desde la largada, pedido por el dueño: lo aprendido en las pruebas se incorpora de fábrica en cada versión. Pasos en `_shared/ritmo.md`.
- La app viene activa por defecto y solo funciona en `asa26`.
- Realismo primero, pedido por el dueño. La IA debe superar al jugador limpio, para que aprenda de ella: sin agarre ni potencia extra.
- Mismas reglas para todos: dejarle más distancia al jugador es una ventaja injusta. Los roces de costado se aceptan. Estado y lecciones en `_shared/respeto.md`.
- Ninguna mejora puede empeorar lo logrado, pedido por el dueño. Control en `_shared/ritmo.md`.

## Abierto
- Mod de auto: usar uno existente o adaptar un Corsa a 8V de serie, con permiso de su autor
