# IA ASA Clase 1

IA competitiva para Assetto Corsa en el Autódromo San Antonio (`asa26`), pensada para la Clase 1 chilena: 1.6 de 8 válvulas con computadora original. Cada piloto decide cuándo atacar, defender, buscar rebufo o esperar, y corre para ganar.

> **En desarrollo.** La app ya funciona en el juego, pero la IA todavía es más lenta que un buen piloto. Última prueba: CSP 0.2.11.

![Mapa de curvas](stages/01_datos/output/mapa.png)

## Qué hace

- Adelanta donde conviene: evalúa la zona, la velocidad y el riesgo antes de lanzarse.
- Corre pegado sin sacarte: aprende dónde frenas, predice lo que viene y busca el costado cuando no cabe detrás. Mismas reglas para ti y para cada IA.
- Usa rebufo, frenada tardía, paso por fuera y cruce a la salida.
- Compite desde la largada, con el ritmo de cada curva ya calibrado y sin recibir agarre ni potencia extra.
- Seis personalidades, con errores bajo presión.
- Experimental: trail braking y contravolante.

## Requisitos

- Assetto Corsa para PC y [Content Manager](https://assettocorsa.club/content-manager.html)
- Custom Shaders Patch (CSP) con apps Lua. Versión probada: 0.2.11
- La pista `asa26` ya instalada; este mod no la incluye

## Instalación

1. Descarga el zip `IA_ASA_Clase1_v…` desde [Releases](https://github.com/nnocvo/ia-asa-clase1/releases) y descomprímelo.
2. Cierra Assetto Corsa y haz doble clic en **`INSTALAR.bat`**. Busca el juego en tus discos, respalda los dos archivos de la pista que modifica y copia el mod.
3. En Content Manager, activa **Use Extended Physics** en la pestaña Drive.
4. Desactiva otras apps que controlen la IA, como Full Send AI o AI Whisperer, y la opción **New AI behavior** de CSP.

Para actualizar, ejecuta `INSTALAR.bat` de la versión nueva. Si Windows avisa que el archivo viene de internet, puedes abrir los `.bat` y `_tools/instalador.ps1` con el Bloc de notas y revisar qué hacen.

**Alternativa manual:**
1. Respalda `ai/fast_lane.ai` y `data/surfaces.ini` de `assettocorsa/content/tracks/asa26/`.
2. Copia `src/app/IA_ASA_Clase1` a `assettocorsa/apps/lua/` y `src/pista/ai/fast_lane.ai` a la carpeta `ai` de la pista.
3. En `surfaces.ini`, dentro de `[SURFACE_0]`, cambia `WAV_PITCH` a `extended-0`. Al final agrega:

```ini
[_SCRIPTING_PHYSICS]
ALLOW_APPS=1
```

## Uso

1. Crea una carrera sin conexión en `asa26` con rivales de IA. La app ya viene activa: compiten desde la largada.
2. Para ver qué hace cada piloto, abre **IA ASA Clase 1** desde la barra lateral.
3. El ritmo de fábrica es para `chevrolet_corsa`. Con otro auto parten más tranquilos y aprenden en carrera.
4. Opcional y experimental: **Pie izquierdo**, **Trail braking y contravolante** y **Ensayos de dirección**.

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

Empieza por [AGENTS.md](AGENTS.md). Pruebas sin abrir el juego: `pip install lupa` y `python _tools/probar.py`. Prueba del instalador: `_tools/probar_instalador.ps1`.

Publicar una versión: [stages/04_release](stages/04_release/CONTEXT.md).

## Créditos

- Pista `asa26`: MrO Tracks (conversión de rFactor)
- Estructura del proyecto: [icm-architect](https://github.com/RinDig/icm-architect), licencia MIT

## Licencia

[GPL-3.0](LICENSE). Puedes usarlo, modificarlo y compartirlo; si distribuyes una versión modificada, debes hacerlo con la misma licencia y con su código. `_tools/links.py` viene de icm-architect y conserva su [licencia MIT](_tools/LICENSE-icm-architect.txt). La pista no forma parte de este proyecto.
