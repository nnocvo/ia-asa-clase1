# Respeto - correr pegado sin sacar a nadie

La meta es ganarle al jugador **limpio**, para que pueda aprender de cómo lo pasan. Por eso no hay distancia de regalo: las reglas son las mismas para el jugador y para cada IA.

`nucleo/respeto.lua` revisa cada orden después de la táctica. Mira 1,8 s hacia adelante, prueba trazadas y niveles de gas o freno, y elige la que más avanza sin un choque. Con pista libre no cambia nada.

| Regla | Cómo |
|---|---|
| Seguir pegado | sabe dónde frena cada rival; si frena parejo se le pega más, si varía deja más margen |
| Sin lugar detrás | busca el costado; levanta o frena solo si tampoco cabe ahí |
| Curva | con medio auto al lado hay que dejar espacio; si no, la línea es del que va adelante |
| Después de pasar | no se cruza hasta que haya lugar |
| Quien va adelante | mantiene su línea: evitar el golpe le toca al de atrás |
| Roce de costado | se acepta: cuesta poco |
| Golpe por detrás | cuesta mucho, y más cuanto más fuerte |

## Nunca quedar parado

- Bajo 22 km/h la app suelta el auto: lo maneja la IA original del juego hasta que pasa 40 km/h. Excepción: los 9 s de la largada.
- Un auto que va mucho más lento que su perfil se trata como en problemas: no se espera que acelere.

Motivo: en la v0.5.0 los autos detenidos tenían el gas limitado y la línea fija. La simulación no sirve para validar un atasco, porque no tiene marcha atrás ni empujones: se confirma en el juego.

## Perfiles

`datos/perfiles.lua` trae la velocidad en 200 puntos de la vuelta para la IA y para un jugador, medidas en la prueba de la v0.4.0. Se parte de ahí y se corrige en cada vuelta con lo que hace cada auto.

Dato que explica los choques de la v0.4.0: el jugador frena unos 20 m antes que la IA en C3, C4 y C6, y en C8 varía entre 13 y 48 m.

## Límites

- Una frenada muy inesperada todavía puede terminar en contacto.
- El freno de emergencia usa `ac.overrideCarControls`. Si falla, la app avisa y queda solo levantar el gas.

## Cómo se mide

El informe registra cada `toque` como `roce` o `golpe`, cada `trompo` en los 5 s siguientes y dónde frena el jugador. Metas: 0 golpes fuertes por detrás al jugador, más de 5 km/h de diferencia, y 0 trompos provocados.

`_tools/sim_carrera.lua` corre carreras con esos perfiles. Las pruebas fallan si suben los golpes, si las IA adelantan menos o si baja su ritmo promedio.
