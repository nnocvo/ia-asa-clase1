# Cambios - historial de versiones

Cada versión lleva un resumen corto y la lista completa. Cómo se escribe: [04_release](stages/04_release/CONTEXT.md).

## 0.6.0 - 2026-12-24

### Resumen

- Vuelve a la conducción de la v0.4.0, la que mejor funcionó: en las 0.5 casi todos los autos quedaban detenidos
- Trazada nueva de C5 a la recta principal: abre antes al salir de C6 y toma C8 más redonda
- El informe anota por qué se detiene cada auto
- Versión de prueba: falta confirmar en el juego que es más rápida

### Completo

#### Nuevo
- Línea de carrera entre C5 y la recta principal según la vuelta óptima calculada; el resto de la pista no cambia
- Registro de cada toque y de los trompos que provoca
- Cuando un auto se detiene, el informe anota gas, freno, marcha, motor y ruedas fuera

#### Cambiado
- Las posiciones de las curvas se ajustaron al largo de la línea nueva
- Lo aprendido con la línea anterior se borra y cada curva parte del ritmo de fábrica

#### Quitado
- La predicción de choques y el freno de emergencia de las versiones 0.5: volverán por partes, cuando se sepa por qué los autos no arrancan

#### Problemas conocidos
- Los choques de la v0.4.0 siguen: la IA espera que el jugador frene donde frena ella
- Un auto que se detiene normalmente no vuelve a arrancar
- La ganancia de la trazada, unos 0,4 s por vuelta, es calculada
- Pie izquierdo, ensayos, trail braking y contravolante son experimentales y vienen apagados

## 0.5.1 - 2026-12-24

### Resumen

- Corregido: tras un choque, los autos se quedaban trabados y terminaban retirados
- Al pasar a otro auto deja más espacio al costado
- Esquiva antes a un auto que quedó cruzado o muy lento
- Versión de prueba: falta confirmarla en el juego

### Completo

#### Corregido
- Con un auto parado adelante, la IA limitaba su gas a 15 % y le fijaba la línea, así que podía no volver a arrancar. En la prueba de la v0.5.0 quedaron detenidos 6 de 7
- La predicción creía que el auto se mueve de lado más rápido de lo real, y por eso atacaba sin espacio en C3

#### Nuevo
- Bajo 22 km/h el auto queda en manos de la IA original del juego hasta volver a rodar; el informe lo registra
- Las carreras simuladas incluyen trompos

#### Cambiado
- El ancho que cuenta como choque sube de 1,65 a 1,95 m, según los toques medidos en el juego
- Un auto muy por debajo de su velocidad normal se trata como en problemas

#### Problemas conocidos
- El ritmo con pista libre no cambió: falta más de 1 s para alcanzar al jugador, sobre todo en C6
- El freno de emergencia usa una función experimental de CSP
- Pie izquierdo, ensayos, trail braking y contravolante son experimentales y vienen apagados

## 0.5.0 - 2026-12-24

### Resumen

- La IA predice lo que hará cada rival: corre pegada y evita el golpe
- Aprende dónde frena cada uno, y ya parte sabiendo que el jugador frena antes que ella
- Si no cabe detrás, busca el costado para pasar
- Mismas reglas para todos, sin distancia de regalo; los roces de costado se aceptan
- Versión de prueba: falta confirmar en el juego que choca menos

### Completo

#### Nuevo
- Predicción de 1,8 s: compara trazadas y niveles de gas o freno, y elige la que más avanza sin chocar
- Perfiles de velocidad de fábrica para la IA y para un jugador, que se corrigen en cada vuelta
- Freno de emergencia cuando el golpe por detrás es inminente
- Registro de cada toque, separado en roce y golpe, y de los trompos que provoca
- El informe muestra dónde frena el jugador en cada curva y cuánto varía
- El análisis compara cada carrera con la mejor versión probada y avisa si algo empeoró

#### Cambiado
- En paralelo mantiene su carril en vez de moverse a una posición fija
- El espacio se mide en metros reales, no en proporción al ancho de la pista
- Ya no ataca en C6: no hay lugar
- Tras un golpe, el auto que venía atrás va 20 s con más cuidado; tras un roce, no
- Las curvas con tráfico no cuentan para aprender el ritmo

#### Corregido
- La IA esperaba que el jugador frenara donde frena ella, unos 20 m más tarde en C3, C4 y C6
- Podía cerrarse sobre un auto que iba al lado

#### Problemas conocidos
- El ritmo con pista libre no cambió: la mejor IA sigue 1,16 s detrás del jugador, sobre todo a la salida de C6 y C8
- El freno de emergencia usa una función experimental de CSP
- Pie izquierdo, ensayos, trail braking y contravolante son experimentales y vienen apagados

## 0.4.0 - 2026-12-24

### Resumen

- La IA compite desde la largada: el ritmo de cada curva viene calibrado de fábrica
- Menos golpes en C6 y despistes en C2
- Mejor salida de C4 y C8, donde entraba demasiado rápido
- Nuevo y experimental: pie izquierdo, freno y gas a la vez en plena curva
- Versión de prueba: falta confirmar estos cambios en el juego

### Completo

#### Nuevo
- Ritmo de fábrica por curva para `chevrolet_corsa`, calculado con las pasadas de la IA en dos carreras
- Pie izquierdo experimental, con casilla propia
- Ensayos de dirección en los autos 5 y 6, para comparar ajustes en una misma carrera
- El informe graba la mejor vuelta del jugador y de la IA: trazada, velocidad, gas, freno y volante
- El análisis compara pedales por curva y velocidad en la recta principal

#### Cambiado
- La app viene activa por defecto y solo funciona en `asa26`
- Cada curva se califica hasta la frenada siguiente, para aprender a salir bien
- El aprendizaje solo afina cerca del valor de fábrica
- C4, C3 y C8 van con menos ritmo de entrada
- Ya no usa la velocidad del jugador como referencia: llevaba a entrar demasiado rápido
- "Olvidar el ritmo aprendido" ahora es "Volver al ritmo de fábrica"

#### Corregido
- En C6 el ritmo subía hasta provocar golpes: 3 abandonos en la última prueba
- Los autos detenidos en boxes o fuera de pista ya no cuentan como rivales al lado
- Tras un golpe o despiste, el auto va un minuto con más cuidado

#### Problemas conocidos
- En la prueba de la v0.3.0, la mejor IA quedó a 3,27 s del jugador y 3 de 7 abandonaron
- La recta principal todavía esconde más de 1 s: esta versión la mide para explicarlo
- Pie izquierdo, ensayos, trail braking y contravolante son experimentales y vienen apagados

## 0.3.0 - 2026-12-24

### Resumen

- La IA parte más rápida y aprende por resultado: tiempo y salida de cada curva
- Usa tus propias vueltas para saber cuánto le falta en cada curva
- Corregida la horquilla C6, donde llegaba pasada y perdía hasta 2 s
- Largada ordenada: cada auto mantiene su carril
- Versión de prueba: falta confirmar el nuevo ritmo en el juego

### Completo

#### Nuevo
- Ritmo inicial por curva para `chevrolet_corsa`, calculado con la carrera de prueba de la v0.2.0
- La velocidad mínima del jugador, con el mismo auto, guía cuánto subir en cada curva
- Informe con deslizamiento por curva, porcentaje de tiempo en cada estado y resultado del aprendizaje

#### Cambiado
- El ritmo se ajusta por tiempo de tramo y velocidad de salida, ya no por deslizamiento
- C5 y C6 se aprenden juntas, porque la frenada de C6 empieza en C5
- La IA levanta menos cuando sigue de cerca a otro auto
- Lo aprendido con la v0.2.0 se descarta: estaba mal calibrado

#### Corregido
- La IA bajaba su ritmo en C1, C2, C4 y C8 aunque el auto tenía agarre de sobra
- La IA no frenaba a tiempo para C6
- La largada empezaba en modo paralelo y los autos se movían de carril
- Aviso falso de auto detenido en la grilla y al terminar la carrera

#### Problemas conocidos
- En la prueba de la v0.2.0, la mejor IA quedó a 3,58 s del jugador
- Los valores iniciales son para `chevrolet_corsa`; otros autos parten más conservadores y aprenden en carrera
- No está confirmado que el juego avise cuando un auto de la IA se sale de la pista
- El trail braking y el contravolante siguen siendo experimentales y vienen apagados

## 0.2.0 - 2026-12-24

### Resumen

- La IA aprende el ritmo de cada curva y lo recuerda para la próxima carrera
- Corregido el trail braking, que frenaba mal y cortaba el gas
- Mide cada curva de la IA y del jugador para ver dónde se pierde tiempo
- Versión de prueba: la mejora de ritmo falta confirmarla en el juego

### Completo

#### Nuevo
- Aprendizaje de agarre y frenada por curva, compartido entre autos del mismo modelo y guardado entre carreras
- Botón para olvidar el ritmo aprendido
- Tiempo, punta, velocidad mínima y salida de cada curva en el informe, para la IA y el jugador
- Registro del modelo de auto, del nivel de IA y de los autos que quedan detenidos
- `_tools/analizar.py`: compara a la mejor IA con el jugador curva por curva
- Ícono de la app

#### Cambiado
- La app fija la IA al 100 % de nivel mientras está activa y restaura el valor al apagarla
- El trail braking solo alarga la frenada de la IA y dura como máximo 0,9 s
- El código va sin comentarios; las convenciones están en `_shared/codigo.md` y las pruebas lo exigen

#### Corregido
- El trail braking leía su propio freno como si fuera de la IA: quedaba hasta 3 s sin gas y llegaba pasado a las curvas

#### Problemas conocidos
- En la primera prueba con la v0.1.0, la mejor IA quedó a 6,92 s por vuelta del jugador y algunos autos no completaron vueltas
- La IA necesita varias vueltas con pista libre para aprender un auto nuevo
- El trail braking y el contravolante siguen siendo experimentales y vienen apagados

## 0.1.0 - 2026-12-24

### Resumen

- Rivales que atacan, defienden y corren para ganar en San Antonio
- Seis personalidades, con errores bajo presión
- Trail braking y contravolante experimentales
- Instalador de doble clic que respalda y restaura la pista
- Versión de prueba: aún sin validar dentro del juego

### Completo

#### Nuevo
- Árbol de decisiones por piloto: ritmo, rebufo, ataque, cruce, preparar salida, seguir, defender, paralelo, largada, ceder y evitar
- Cálculo de riesgo antes de cada adelantamiento, con más urgencia en las últimas vueltas
- Defensa de un solo movimiento por recta y espacio para el rival en paralelo
- Mapa de las 8 curvas de `asa26` con zonas de adelantamiento
- Línea de carrera calculada y ancho real de la calzada, unos 8 m
- Trail braking y contravolante para tracción delantera, apagados por defecto
- Ventana en el juego con el estado de cada piloto y prueba guiada de control
- Registro de tiempos de vuelta y `TRAER-INFORME.bat` para reportar problemas
- `INSTALAR.bat` y `DESINSTALAR.bat`: buscan el juego, respaldan y restauran
- Licencia GPL-3.0

#### Problemas conocidos
- Sin validar en el juego: los controles de CSP pueden comportarse distinto a lo previsto
- La línea de carrera es una candidata; en unos 200 m el ancho de pista se estimó
- El instalador modifica `surfaces.ini`, lo que puede impedir entrar a servidores que verifiquen la pista
