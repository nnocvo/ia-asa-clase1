# IA ASA Clase 1

IA competitiva para Assetto Corsa en el Autódromo San Antonio (`asa26`), pensada para la Clase 1 chilena: 1.6 de 8 válvulas con computadora original. Cada piloto decide cuándo atacar, defender, buscar rebufo o esperar, y corre para ganar.

> **Versión 0.1, en desarrollo.** Todavía no está validada dentro del juego.

![Mapa de curvas](stages/01_datos/output/mapa.png)

## Qué hace

- Adelanta donde conviene: evalúa la zona, la velocidad y el riesgo antes de lanzarse.
- Defiende con un solo movimiento y deja espacio cuando van en paralelo.
- Usa rebufo, frenada tardía, paso por fuera y cruce a la salida.
- Seis personalidades, con errores bajo presión.
- Experimental: trail braking y contravolante.

## Requisitos

- Assetto Corsa para PC y [Content Manager](https://assettocorsa.club/content-manager.html)
- Custom Shaders Patch (CSP) con apps Lua. Versión probada: pendiente
- La pista `asa26` ya instalada; este mod no la incluye

## Instalación

1. Descarga y descomprime `IA_ASA_Clase1_instalador.zip` desde **Releases**.
2. Cierra Assetto Corsa y haz doble clic en **`INSTALAR.bat`**. Busca el juego en tus discos, respalda los dos archivos de la pista que reemplaza y copia el mod.
3. En Content Manager, activa **Use Extended Physics** en la pestaña Drive.
4. Desactiva otras apps que controlen la IA, como Full Send AI o AI Whisperer, y la opción **New AI behavior** de CSP.

Para actualizar, ejecuta `INSTALAR.bat` de la versión nueva. Si Windows avisa que el archivo viene de internet, puedes abrir los `.bat` y `_tools/instalador.ps1` con el Bloc de notas y revisar qué hacen.

**Alternativa manual:** respalda `ai/fast_lane.ai` y `data/surfaces.ini` de `assettocorsa/content/tracks/asa26/` y arrastra `IA_ASA_Clase1.zip` a Content Manager.

## Uso

1. Crea una carrera sin conexión en `asa26` con rivales de IA.
2. En la pista, abre la app **IA ASA Clase 1** desde la barra lateral.
3. Marca **IA activa**. La ventana muestra qué está haciendo cada piloto.
4. Opcional: marca **Trail braking y contravolante (experimental)**.

## Problemas frecuentes

| Qué ves | Qué hacer |
|---|---|
| "La pista no autoriza el control físico" | Ejecuta `INSTALAR.bat` con el juego cerrado y revisa Use Extended Physics |
| Mensajes que empiezan con `!` | Tu versión de CSP no tiene esa función; ejecuta `TRAER-INFORME.bat` y adjunta `ultimo-informe.txt` al reporte |
| No puedes entrar a un servidor con `asa26` | Ejecuta `DESINSTALAR.bat` |
| Un auto gira raro o queda frenado | Desmarca la opción experimental |

## Desinstalar

Haz doble clic en `DESINSTALAR.bat`: restaura la pista y borra la app. Si instalaste a mano, restaura tus respaldos y borra `assettocorsa/apps/lua/IA_ASA_Clase1`.

## Para desarrollar

Empieza por [AGENTS.md](AGENTS.md). Pruebas sin abrir el juego: `pip install lupa` y `python _tools/probar.py`. Crear el zip: `python _tools/empaquetar.py`.

## Créditos

- Pista `asa26`: MrO Tracks (conversión de rFactor)
- Estructura del proyecto: [icm-architect](https://github.com/RinDig/icm-architect), licencia MIT
- Proyecto gratuito y sin monetización. Licencia: por definir antes del primer release
