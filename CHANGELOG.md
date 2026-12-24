# Cambios - historial de versiones

Cada versión lleva un resumen corto y la lista completa. Cómo se escribe: [04_release](stages/04_release/CONTEXT.md).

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
