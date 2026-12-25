# Ciclo de trabajo - medir, decidir, probar, publicar

La unidad que se repite es una mejora: se ajustan datos, se cambia la decisión, se prueba en pista.

| Etapa | Trabajo | Estado |
|---|---|---|
| `01_datos` | pista, línea y autos | pista medida; auto de referencia definido, mod `chevrolet_corsa` en uso |
| `02_decision` | árbol y técnicas de conducción | versión 0.5.1, ver su `check.md` |
| `03_prueba-en-juego` | instalar, correr, anotar | v0.5.0 rechazada: 6 de 7 IA detenidas; la mejor sigue siendo la v0.4.0; falta probar la v0.5.1 |
| `04_release` | publicar con changelog corto y completo | v0.5.1, ver [releases](https://github.com/nnocvo/ia-asa-clase1/releases) |

Estable: `_shared/`. Nuevo en cada vuelta del ciclo: `output/` de cada etapa.

## Hoja de ruta

1. Correr pegado sin golpes: probar la v0.5.1.
2. Superar al jugador: línea que abra a la salida de C6 y C8, donde se va casi todo el segundo que falta. Metas de [ritmo](_shared/ritmo.md).
3. Confirmar trail braking y contravolante con 1 auto.
4. Duelo de 2 autos.
5. Parrilla completa y largada.
6. Ajustar personalidades con carreras solo de IA.
7. Release estable. Las 0.x son versiones de prueba.
