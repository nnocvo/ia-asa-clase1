# Vuelta óptima teórica - `chevrolet_corsa` en `asa26`

**54,9 s**, con un margen razonable de 54 a 55,5 s. Calculada el 24-12-2026. Mapa: [vuelta-optima.png](vuelta-optima.png)

## Método
Control óptimo: se buscan a la vez la trazada, el gas y el freno que minimizan el tiempo de una vuelta lanzada, en 800 puntos.

- Agarre por eje, con la elipse que reparte entre girar y acelerar o frenar
- Tracción delantera y transferencia de peso al acelerar y frenar
- Potencia, aire, rodadura y pendiente de la pista (12 m de desnivel)
- Ancho medido de la calzada, con las ruedas dentro del asfalto

## De dónde salen los datos del auto
- **Potencia: 75 W por kg**, unos 95 hp a la rueda si pesa 950 kg. Sale de las velocidades del jugador; las dos rectas dan el mismo valor con menos de 0,5 km/h de error.
- **Agarre: 1,20.** Es el menor que permite explicar los mejores tramos que el jugador ya hizo. Con menos, el "mínimo teórico" saldría más lento que la realidad.

## Resultado (s)

| Tramo | Óptimo | Mejor del jugador | Mejor de la IA | Mínima óptima (km/h) |
|---|---|---|---|---|
| C1 | 9,92 | 10,48 | 11,51 | 129 |
| C2 | 6,24 | 6,00 | 6,13 | 86 |
| C3 | 15,41 | 15,62 | 15,84 | 100 |
| C4 | 10,34 | 10,69 | 11,40 | 64 |
| C5 | 3,74 | 3,81 | 4,14 | 77 |
| C6 | 3,72 | 3,76 | 4,10 | 57 |
| C7 | 3,38 | 3,33 | 3,77 | 86 |
| C8 | 2,14 | 2,20 | 2,13 | 84 |
| Total | 54,90 | 55,89 | 59,02 | |

Los mejores tramos son de vueltas distintas. Un tramo suelto puede bajar del óptimo si se sacrifica el siguiente.

- Con la línea que hoy usa la IA, un piloto perfecto haría 56,6 s: la línea cuesta hasta 1,7 s.

## Cuánto cambia si los datos no son exactos

| Cambio | Efecto |
|---|---|
| Agarre 3 % mayor o menor | 0,6 s menos o más |
| Potencia 5 % mayor o menor | 0,25 s menos o más |
| Usar 40 cm más de pista por lado | 0,5 s menos |

No incluye temperatura ni desgaste de neumáticos, baches, cambios de marcha ni rebufo.
