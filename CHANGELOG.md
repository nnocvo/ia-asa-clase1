# Cambios - historial de versiones

Cada versión lleva un resumen corto y la lista completa. Cómo se escribe: [04_release](stages/04_release/CONTEXT.md).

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
