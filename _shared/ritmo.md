# Ritmo - metas y parámetros

## Metas, en orden

| Paso | Se logra cuando | v0.1.0 | v0.2.0 |
|---|---|---|---|
| 1. Terminar | todos completan 10 vueltas sin quedar detenidos | no | **sí, los 7** |
| 2. Alcanzar | mejor IA a menos de 2 s del jugador, mismo auto | +6,92 s | +3,58 s |
| 3. Pelear | mejor IA a menos de 0,5 s y todos dentro de 2 s | - | entre ellos: 1,58 s |
| 4. Referencia | cerca del tiempo real de [autos.md](autos.md) | - | mejor IA a 4,4 s |

No se pasa al paso siguiente sin cumplir el anterior.

## Cómo aprende

- En cada curva sube el agarre que la IA cree tener y mira el **resultado**: tiempo del tramo y velocidad de salida.
- Si mejora, sigue. Si empeora dos veces, vuelve al mejor valor y no pasa de ahí. Si se sale, baja.
- La velocidad mínima del jugador con el mismo auto marca cuánto falta y agranda el paso.
- Si pasa a menos del 72 % de esa velocidad es que llegó pasada: frena antes, no baja el agarre.
- C5 y C6 comparten valor (`enlaza`): la frenada de C6 empieza dentro de C5.
- Solo cuenta con pista libre. Se comparte entre autos iguales y queda guardado.
- No se regala agarre, potencia ni peso.

El deslizamiento se registra pero ya no decide: con el Corsa superaba el umbral mucho antes del límite real.

## Parámetros

| Parámetro | Dónde | Efecto |
|---|---|---|
| `agarre`, `freno`, `vMin` por curva y auto | `datos/ritmos.lua` | punto de partida y velocidad mínima de referencia, en km/h |
| `pasoMin`, `pasoMax`, `pasoLibre` | `nucleo/ritmo.lua` | cuánto sube por pasada |
| `tolerancia`, `fallasParaVolver` | `nucleo/ritmo.lua` | cuándo decide que empeoró |
| `muyLento` | `nucleo/ritmo.lua` | cuándo decide que llegó pasada |
| `ritmo` | `datos/pilotos.lua` | separa rápidos de lentos, unas décimas |
| `tPeligro` | `nucleo/decision.lua` | qué tan pronto levanta por el auto de adelante |

En el informe: `ritmo` muestra por curva agarre actual / mejor / techo / freno. `conducta` muestra el porcentaje de tiempo en cada estado y el resultado de cada curva.
