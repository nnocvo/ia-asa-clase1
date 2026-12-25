# Ritmo - metas y parámetros

## Metas, en orden

| Paso | Se logra cuando | v0.1.0 | v0.2.0 | v0.3.0 | v0.4.0 |
|---|---|---|---|---|---|
| 1. Terminar | todos completan 10 vueltas sin quedar detenidos | no | **sí, los 7** | no: 3 abandonos en C6 | casi: 1 abandono en C8 |
| 2. Alcanzar | mejor IA a menos de 2 s del jugador, mismo auto | +6,92 s | +3,58 s | +3,27 s | **sí, +1,16 s** |
| 3. Pelear | mejor IA a menos de 0,5 s y todos dentro de 2 s | - | entre ellos: 1,58 s | - | entre ellos: 0,67 s |
| 4. Superar | la mejor IA iguala o baja el récord del jugador, 57,043 s, sin ayudas | - | - | - | faltan 2,17 s |
| 5. Referencia | cerca del tiempo real de [autos.md](autos.md) | - | mejor IA a 4,4 s | mejor IA a 3,5 s | mejor IA a 2,4 s |

No se pasa al paso siguiente sin cumplir el anterior. Los pasos 2 y 3 comparan dentro de la misma carrera; el 4, contra el [récord](../stages/01_datos/output/jugador.md). Límite físico del auto en el juego: 54,9 s, ver [vuelta óptima](../stages/01_datos/output/vuelta-optima.md).

## Ninguna versión puede empeorar

`_shared/referencia.json` guarda el resultado de la mejor versión probada. `_tools/analizar.py` compara cada informe y marca `EMPEORÓ` si la IA pierde más de 0,30 s o terminan menos autos.

- Si empeora, se vuelve a la versión anterior o se corrige antes de sumar algo nuevo.
- Si mejora y el dueño aprueba, se actualiza la referencia.
- El ritmo de fábrica está bloqueado: las pruebas fallan si cambia sin actualizar la referencia.
- Un cambio importante por versión, para saber qué causó cada resultado.

## Ritmo de fábrica

La IA compite desde la largada: `datos/ritmos.lua` trae el mejor valor de cada curva según las carreras ya analizadas. **Nunca se vuelve a partir de cero.** Con cada informe nuevo:

1. Agrupar las pasadas de la IA por agarre y sumar el tiempo de la curva **más el tramo siguiente**.
2. Elegir el valor con mejor mediana y pocas pasadas malas; ante empate, el más bajo.
3. Actualizar `datos/ritmos.lua` y subir `version`, para que los PC tomen los valores nuevos.

| Curva | Fábrica v0.4.0 | Por qué |
|---|---|---|
| C1 | 1,30 | mejor mediana entre 1,28 y 1,36 |
| C2 | 1,34 | sobre 1,56 empiezan los despistes |
| C3 | 1,20 | con 1,60 hubo 19 % de pasadas malas |
| C4 | 0,92 | sale a 78 km/h; con 1,44 salía a 66 |
| C5 y C6 | 1,25 | más rápido que 1,76 y lejos de los golpes |
| C7 | 1,34 | mejor zona entre 1,28 y 1,44 |
| C8 | 1,62 | mejor que 1,90 sumando la recta |

## Cómo afina

- Mide cada curva desde su frenada hasta la frenada siguiente: importa cómo sale, no solo cómo entra.
- Prueba pasos de 0,02 y promedia 4 pasadas limpias antes de decidir. Si empeora, prueba al otro lado y después se queda con el mejor.
- Con un auto conocido no se aleja más de 0,08 del valor de fábrica. Con uno desconocido parte en 1,10 y puede moverse 0,50.
- Si se sale, baja 0,04 y no vuelve a ese valor. Tras un golpe o despiste, ese auto va 60 s con más cuidado.
- C5 y C6 comparten valor (`enlaza`).
- Solo cuenta con pista libre. No se regala agarre, potencia ni peso.

## Parámetros

| Parámetro | Dónde | Efecto |
|---|---|---|
| `agarre`, `freno` por curva y auto | `datos/ritmos.lua` | ritmo de fábrica |
| `paso`, `pasadas`, `mejora`, `margenFabrica` | `nucleo/ritmo.lua` | cómo afina |
| `ritmo` | `datos/pilotos.lua` | separa rápidos de lentos, unas décimas |
| `tPeligro` | `nucleo/decision.lua` | qué tan pronto levanta por el auto de adelante |
| `pieGas`, `pieFreno`, `pieEntra`, `pieMax` | `nucleo/tecnica.lua` | dosis del pie izquierdo |

En el informe: `ritmo` muestra por curva agarre actual / mejor / techo / freno; `conducta`, el tiempo en cada estado; `traza`, la mejor vuelta del jugador y de la IA en 400 puntos: x, z, km/h, gas %, freno %, volante.
