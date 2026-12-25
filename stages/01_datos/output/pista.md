# Pista asa26 - datos medidos y zonas de adelantamiento

Medido desde los archivos de la pista el 24-12-2026. Mapa: [mapa.png](mapa.png)

- Largo: 1.598 m por el centro, 1578 m por la línea de la IA. Gira en sentido antihorario. Parrilla de 32.
- Calzada real: unos 8 m (mediana 7,75 m, malla física). El `fast_lane.ai` original declaraba hasta 8 m **por lado**, o sea pasto como pista.
- El `fast_lane.ai` original es el centro de la calzada, no una línea de carrera; su propio informe lo declara experimental.
- Línea de la IA desde la v0.6.0: de C5 a la recta principal sigue la [vuelta óptima](vuelta-optima.md); el resto es la candidata original. Comparación: [linea-c6-c8.png](linea-c6-c8.png). El radio mínimo de C6 sube de 12,8 a 17,7 m y el de C8 de 20 a 25 m; el cálculo da 0,40 s menos por vuelta.
- A la salida de C8 el jugador pasa hasta 3 m por fuera del ancho medido en sus mejores vueltas: ahí la calzada útil parece más ancha. La línea todavía no usa ese espacio.
- `surfaces.ini` original no autoriza física por scripts. Lo agrega el instalador.

| Curva | Lado | Frena (m) | Vértice (m) | Entrada → vértice (km/h) | Ancho mín. (m) | Adelantar | Nota |
|---|---|---|---|---|---|---|---|
| C1 | izquierda | 178 | 216 | 128 → 112 | 7.2 | 0.45 | Rápida; el que sale mejor de C8 llega a la par. Exterior posible. |
| C2 | izquierda | 280 | 360 | 117 → 70 | 7.7 | 0.50 | Encadenada con C1. Su salida lanza la recta larga. |
| C3 | izquierda | 795 | 874 | 143 → 78 | 9.0 | 0.95 | Zona principal: rebufo y frenada fuerte tras la recta más larga. |
| C4 | izquierda | 1056 | 1135 | 118 → 53 | 7.0 | 0.85 | Segunda mejor zona: horquilla larga, permite el cruce a la salida. |
| C5 | izquierda | 1268 | 1288 | 99 → 72 | 7.2 | 0.20 | Colocación para C6; pasar aquí compromete la siguiente. |
| C6 | derecha | 1288 | 1314 | 72 → 41 | 7.5 | 0.40 | Muy cerrada. Solo si el rival se abre. |
| C7 | derecha | 1388 | 1409 | 84 → 67 | 8.0 | 0.05 | Sin espacio real para dos autos. |
| C8 | izquierda | 1436 | 1458 | 79 → 51 | 8.2 | 0.20 | Clave para la recta principal: priorizar tracción. |

## Supuestos
- Velocidades: modelo simple con 950 kg, unos 85 hp a la rueda (supuesto para un 1.6 8V con computadora original), tracción delantera y agarre 1,10. Vuelta estimada 61,1 s con la línea candidata y 65,0 s por el centro. Sirven para comparar curvas, no como tiempo real.
- Las notas de adelantamiento son un juicio inicial a partir de velocidad, largo de frenada y ancho.
- En unos 200 m (recta de meta, salida de C2, C4 y C8) la malla tiene parches y el ancho se interpoló: revisar en el juego.
