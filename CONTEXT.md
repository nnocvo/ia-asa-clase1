# Ciclo de trabajo - medir, decidir, probar, publicar

La unidad que se repite es una mejora: se ajustan datos, se cambia la decisión, se prueba en pista.

| Etapa | Trabajo | Estado |
|---|---|---|
| `01_datos` | pista, línea y autos | pista medida; línea nueva de C5 a la recta; auto de referencia definido, mod `chevrolet_corsa` en uso |
| `02_decision` | árbol y técnicas de conducción | versión de la 0.4.0, ver su `check.md` |
| `03_prueba-en-juego` | instalar, correr, anotar | v0.5.0 y v0.5.1 rechazadas: 6 y 5 de 7 IA detenidas; la mejor es la v0.4.0; falta probar la v0.6.0 |
| `04_release` | publicar con changelog corto y completo | v0.6.0, ver [releases](https://github.com/nnocvo/ia-asa-clase1/releases) |

Estable: `_shared/`. Nuevo en cada vuelta del ciclo: `output/` de cada etapa.

## Hoja de ruta

1. Superar al jugador: probar la línea nueva de C6 y C8 de la v0.6.0. Metas de [ritmo](_shared/ritmo.md).
2. Correr pegado sin golpes ni autos detenidos, por partes: [respeto](_shared/respeto.md).
3. Confirmar trail braking y contravolante con 1 auto.
4. Duelo de 2 autos.
5. Parrilla completa y largada.
6. Ajustar personalidades con carreras solo de IA.
7. Release estable. Las 0.x son versiones de prueba.
