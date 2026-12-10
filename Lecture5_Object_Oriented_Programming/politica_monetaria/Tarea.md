# Tarea: clase `PanelInflacion`

Equivale al problema `piecewise_polynomial` del curso original: una clase nueva
que **envuelve** un arreglo de objetos de otra clase (composición).

## Tarea 1: estructura

Cree la carpeta `@PanelInflacion` con `PanelInflacion.m` (clase de valor) y un
archivo por método. Todas las fechas son fechas IRIS (`mm(2024,12)`).
Las propiedades son:

- `series`: arreglo de objetos `SerieInflacion`
- `meta`: meta de inflación (por defecto 4)
- `tolerancia`: margen de tolerancia (por defecto 1)

El constructor debe aceptar:

- cero argumentos: panel vacío;
- un `PanelInflacion`: copiarlo;
- un arreglo de `SerieInflacion`, con `meta` y `tolerancia` opcionales.


## Tarea 2: métodos

| Método | Qué devuelve |
|---|---|
| `promedio(panel)` | `SerieInflacion` con el promedio de todos los países, mes a mes |
| `dispersion(panel)` | `SerieInflacion` con la desviación estándar entre países, mes a mes |
| `ranking(panel, fecha)` | Nombres de los países ordenados de mayor a menor inflación en esa fecha |
| `dentroDeMeta(panel, fecha)` | Vector lógico, un valor por país |
| `minus(panel, numero)` | Un `PanelInflacion` nuevo con cada serie menos el número |
| `disp(panel)` | Resumen: número de países, periodo y meta |
| `plot_it(panel)` | Todas las series y el promedio, con la banda de la meta |

**Pista:** las propiedades `fechas` y `valores` de cada `SerieInflacion` se
pueden leer. Por ejemplo, el promedio se puede calcular juntando los valores en
una matriz (`[panel.series.valores]`) y creando una `SerieInflacion` nueva con el
constructor.

## Tarea 3: preguntas con `inflacion_paises.csv`

A. ¿Qué país tuvo la inflación promedio más alta en 2023? ¿Y en 2024?
B. ¿En qué mes fue mayor la dispersión entre países?
C. ¿Cuántos meses estuvo Guatemala dentro de 4% ± 1?
D. ¿Cuál era el ranking de países en diciembre de 2024?

## Tarea 4 (opcional): herencia

1. Agregue a `PaisGT` un método `comunicado(gua, tasaAnterior)` (archivo
   `@PaisGT/comunicado.m`) que imprima, por ejemplo: *"La tasa líder se
   mantuvo en 5.00%"*, o *"subió 25 pb"* / *"bajó 50 pb"*.
2. Cree `@PaisCR/PaisCR.m`, una clase que herede de `Pais` para Costa Rica
   (meta 3% ± 1). ¿Qué hay que escribir y qué se obtiene gratis por herencia?
3. Explique por qué `gua.decidir(...)` sin `gua = ` no cambia nada. ¿Qué
   cambiaría si `Pais` heredara de `handle`?
