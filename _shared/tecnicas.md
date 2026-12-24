# Técnicas de conducción - qué hace la IA y cómo se traduce

El juego conduce. Para la táctica, la app mueve estos controles: posición lateral, punto de frenada, límite de gas y cautela.

| Técnica real | Estado | Traducción |
|---|---|---|
| Rebufo | `REBUFO` | se alinea detrás del rival y baja la cautela |
| Frenada tardía por el interior | `ATACAR` | toma el interior y frena un poco después |
| Paso por el exterior | `ATACAR` | solo en curvas marcadas `exterior` y con el interior cerrado |
| Cruce o tijera | `CRUCE` | entra abierto, frena antes, sale con mejor línea |
| Sacrificar la entrada | `PREPARAR` | frena antes si la salida da a una recta |
| Presión en los espejos | `SEGUIR` | se asoma al interior sin tirarse |
| Defensa de un movimiento | `DEFENDER` | cubre el interior una sola vez por recta |
| Dejar un auto de espacio | `PARALELO` | mantiene su carril hasta separarse; el espacio lo cuida [respeto](respeto.md) |
| Largada ordenada | `LARGADA` | conserva carril los primeros 9 s |
| Error bajo presión | todos | un punto de frenada largo, según consistencia |

## Trail braking y contravolante (experimental, apagado por defecto)
Viven en `nucleo/tecnica.lua` y escriben sobre volante, freno y gas solo mientras hacen falta. El resto del tiempo conduce el juego.

- **Trail braking:** alarga el final de la frenada de la IA hasta 0,9 s, una vez por curva, y solo si va más rápido que el mínimo que ese auto ya logró ahí. En la simulación gana 0,1 s por curva cerrada. `trail`, `trailMax` y `ayMax` regulan el riesgo.
- **Contravolante:** se activa si la cola desliza más de 8 grados y el auto gira más de lo que pide la curva. Corrige con el volante, suelta el freno y da 40 % de gas, porque la tracción delantera endereza el auto.
- **Pie izquierdo:** si la IA va de trompa en plena curva y ya soltó el freno, mantiene 50 % de gas con 4 % de freno hasta 1,2 s. Imita al hermano del dueño, que frena y acelera a la vez. Tiene casilla propia. La dosis se ajustará con sus pedales, que ahora quedan en el informe.
- **Personalidad:** `consistencia` define cuánto tarda en reaccionar (0,05 a 0,20 s) y con qué precisión.

## Cuándo se ataca
`utilidad = prob - (1 - prob) x costo - espera`. Se ataca si es mayor que 0 y la zona vale al menos 0,42, igual contra el jugador que contra otra IA. La agresividad y las últimas vueltas bajan el costo; la paciencia sube la espera en zonas malas.
