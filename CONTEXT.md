# Ciclo de trabajo - medir, decidir, probar, publicar

La unidad que se repite es una mejora: se ajustan datos, se cambia la decisión, se prueba en pista.

| Etapa | Trabajo | Estado |
|---|---|---|
| `01_datos` | pista, línea y autos | pista medida; auto de referencia definido, mod `chevrolet_corsa` en uso |
| `02_decision` | árbol y técnicas de conducción | versión 0.4, ver su `check.md` |
| `03_prueba-en-juego` | instalar, correr, anotar | v0.3.0 probada: IA a 3,27 s y 3 abandonos; falta probar la v0.4.0 |
| `04_release` | publicar con changelog corto y completo | v0.4.0, ver [releases](https://github.com/nnocvo/ia-asa-clase1/releases) |

Estable: `_shared/`. Nuevo en cada vuelta del ciclo: `output/` de cada etapa.

## Hoja de ruta

1. Terminar y alcanzar al jugador: metas de [ritmo](_shared/ritmo.md).
2. Validar o corregir la línea candidata con los datos por curva.
3. Confirmar trail braking y contravolante con 1 auto.
4. Duelo de 2 autos.
5. Parrilla completa y largada.
6. Ajustar personalidades con carreras solo de IA.
7. Release estable. Las 0.x son versiones de prueba.
