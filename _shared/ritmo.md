# Ritmo - metas y parámetros

## Metas, en orden

| Paso | Se logra cuando | Hoy (v0.1.0) |
|---|---|---|
| 1. Terminar | todos los autos completan 10 vueltas sin quedar detenidos | 3 de 7 rivales no completaron dos vueltas |
| 2. Alcanzar | mejor IA a menos de 2 s del jugador, mismo auto | +6,92 s |
| 3. Pelear | mejor IA a menos de 0,5 s y todos dentro de 2 s | mejor a peor: 2,1 s |
| 4. Referencia | con el auto de la categoría, cerca del tiempo real de [autos.md](autos.md) | falta el auto |

No se pasa al paso siguiente sin cumplir el anterior.

## Parámetros

| Parámetro | Dónde | Efecto | Partida |
|---|---|---|---|
| Nivel de IA | la app | fuerza de la IA del juego; la app la fija al 100 % y la restaura al apagar | 1 |
| `agarre` por curva | se aprende | cuánto agarre cree tener; más alto pasa más rápido | 1,00 |
| `freno` por curva | se aprende | cuánto confía en el freno; más alto frena más tarde | 0,95 |
| `deslizBajo` / `deslizAlto` | `nucleo/ritmo.lua` | grados del eje delantero que se buscan | 6,5 / 9,0 |
| `ritmo` | `datos/pilotos.lua` | separa rápidos de lentos, unas décimas por vuelta | 0,94 a 1,00 |
| Cautela | `nucleo/decision.lua` | distancia con el auto de adelante | según estado |

## Reglas
- No se regala agarre, potencia ni peso: la IA corre con el mismo auto que el jugador.
- Solo se aprende con pista libre; con tráfico la lentitud es del otro.
- Lo aprendido es por modelo de auto y queda guardado. Con auto o línea nuevos, pulsar "Olvidar el ritmo aprendido".
