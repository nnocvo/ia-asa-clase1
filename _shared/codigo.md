# Código - reglas y convenciones

## Sin comentarios
Ningún archivo propio lleva comentarios ni docstrings. Se acumulan, envejecen y gastan tokens. El nombre explica qué hace; el porqué va una sola vez en `_shared/`. `_tools/probar.py` falla si aparece uno. Excepción: `_tools/links.py`, que es de otro autor.

## Unidades y signos
- Posición en la vuelta: 0 a 1. Lateral: -1 borde izquierdo, 0 línea, +1 borde derecho.
- `gap` en segundos; `cierre` en m/s, positivo si se acercan; `dist` en metros.
- `tecnica.lua`: izquierda positiva, ángulos en radianes, aceleración en g. `volante` es el ángulo total de las ruedas.
- `ritmo.lua`: velocidades en m/s, tiempos en s, deslizamiento en grados del eje delantero. En `datos/ritmos.lua`, `vMin` va en km/h.
- Tramo Cn: desde el fin de la curva anterior hasta el fin de Cn. En el informe: `tiempo/punta/mínima/salida/deslizamiento`, en s, km/h y grados.

## Datos
- `curvas.lua`: `zona` es la calidad para adelantar, `salida` la importancia de salir bien, `exterior` si se puede pasar por fuera, `enlaza` si comparte ritmo con la siguiente.
- `perfiles.lua`: velocidad en km/h en 200 puntos iguales de la vuelta.
- `pilotos.lua`: valores de 0 a 1; se asignan por orden de auto.

## Capas
- `nucleo/` no llama al juego. Solo `IA_ASA_Clase1.lua` usa `ac`, `physics` y `ui`, siempre con llamadas protegidas.
- El contravolante corre en cada cuadro; las decisiones, 10 veces por segundo.
- El instalador edita el `surfaces.ini` del usuario conservando cada byte, y solo respalda archivos que no puso él.
