# API de CSP - lo que usa la app y qué tan seguro es

| Uso | Función | Certeza |
|---|---|---|
| Mover de línea | `physics.setAISplineOffset(auto, -1..1, true)`; -1 es izquierda | usada por otros mods; confirmar el lado |
| Distancia al de adelante | `physics.setAICaution(auto, 0..16)`; normal 1 | experimental según CSP |
| Punto de frenada | `physics.setAIBrakeHint(auto, x)`; se asume que más alto frena más tarde | confirmar en juego |
| Agarre que la IA cree tener | `physics.setAITyresHint(auto, x)`; se asume que más alto pasa más rápido | responde en el juego: en C7 el agarre subió 11 % y la velocidad mínima 8 % |
| Nivel de la IA | `physics.setAILevel(auto, 0..1)` | usada por otros mods |
| Gas máximo | `physics.setAIThrottleLimit(auto, 0..1)` | usada por otros mods |
| Volante, freno y gas directos | `ac.overrideCarControls(auto).steer / .brake / .gas` | EXPERIMENTAL: lo usa el freno de emergencia; confirmar que obedece en autos de la IA, el rango y que suelta el control al dejar de escribir |
| Permiso | `physics.allowed()` | requiere el parche de `surfaces.ini` |
| Ancho a cada lado de la línea | `ac.getTrackAISplineSides(pos)`, x izquierda, y derecha, en metros | usada por otros mods |
| Toques | `car.collisionDepth` sobre 0,005 y `car.collidedWith` (0 es la pista, si no es el auto + 1) | usada por otros mods; confirmar en 0.2.11 |
| Lateral del auto | `ac.worldCoordinateToTrack(pos).x` | usada por otros mods |

Permiso de pista (lo pone el instalador en el archivo del usuario): `WAV_PITCH=extended-0` en `[SURFACE_0]` y `ALLOW_APPS=1` en `[_SCRIPTING_PHYSICS]`.

Los campos que no existan en la versión instalada aparecen en la ventana con `!`. La documentación local de CSP está en `extension/internal/lua-sdk` del juego: es la fuente que manda.

Versión probada: 0.2.11 (build 3465), sin avisos en las dos carreras del 24-12-2026. No cambiarla mientras se ajusta el ritmo, para comparar siempre con lo mismo. El 24-12-2026 la lista pública iba en 0.3.1 estable y 0.3.2-preview67 de prueba; anotar la exacta en cada prueba.

Signo del volante: en CSP, positivo es a la derecha según un proyecto que usa Custom AI. La app igual lo aprende sola.

Plan B si `overrideCarControls` falla: Custom AI, interfaz oficial que lee gas, freno y volante por auto a 333 Hz. Exige un programa externo, activar `CUSTOM_AI` en `new_behaviour.ini` y `ALLOW_CUSTOM_AI_MANIPULATION=1` en `[_EXTRA_PERMISSIONS]` de `surfaces.ini`. Doc: https://docs.acstuff.club/lua/custom-ai/

Historial: hubo cierres del juego con `overrideCarControls` en algunas 0.3.0 preview; el registro de cambios de 0.3.0-preview619 indica que se corrigieron.

Efecto lateral: cambiar `surfaces.ini` puede impedir entrar a servidores en línea que verifiquen la pista.
