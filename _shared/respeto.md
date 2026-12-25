# Respeto - correr pegado sin sacar a nadie

La meta es ganarle al jugador **limpio**, con las mismas reglas para todos y aceptando roces de costado.

**Estado: retirado en la v0.6.0.** La predicción de choques se probó en las versiones 0.5.0 y 0.5.1 y en el juego quedaron detenidas 6 y 5 de 7 IA. El código está en la etiqueta `v0.5.1`.

## Lo aprendido

- El jugador frena unos 20 m antes que la IA en C3, C4 y C6: ahí lo chocan.
- Una IA que baja a menos de unos 8 km/h casi nunca vuelve a arrancar, en ninguna versión. Lo que cambia es cuántas llegan a detenerse.
- En la prueba de la v0.5.1 los tres toques registrados fueron del jugador contra una IA que iba adelante. Uno, a la salida de C8: él iba a 86 km/h y ella a 61.
- Una carrera simulada no muestra autos que no arrancan. Bajar los golpes simulados no basta para publicar.

## Para volver a sumarlo, una parte por versión

1. Saber por qué un auto detenido no arranca. Desde la v0.6.0 el informe anota gas, freno, marcha, motor y ruedas fuera en ese momento.
2. Conocer dónde frena cada rival y levantar antes, sin freno de emergencia.
3. Elegir trazada para esquivar.

Cada parte se queda solo si en el juego terminan al menos los mismos autos que en la referencia.
