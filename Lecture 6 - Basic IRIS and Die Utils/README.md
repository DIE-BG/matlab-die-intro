# Lección 6 · Introducción a IRIS

Tres ejercicios en frecuencia trimestral. Los datos son sintéticos y los
parámetros se calibran en `setparam_*.m`: no se estima ningún modelo. No se
necesita instalar OSST ni las utilidades del DIE para ejecutar estos ejemplos.

## Preparación

En MATLAB, desde la raíz del repositorio del curso, inicializa **IRIS 20191112**.
Si MATLAB ya encuentra `irisstartup`, omite la línea `addpath`.

```matlab
addpath('ruta/al/directorio/IRIS-Toolbox-Release-20191112');
irisstartup;
iris.set('DefaultTimeSeriesConstructor', @tseries);
irisversion
LECTURE_DIR = fullfile(pwd, 'Lecture 6 - Basic IRIS and Die Utils');
```

## 1. Crear series, leer un CSV y obtener una matriz

```matlab
run(fullfile(LECTURE_DIR, 'series_basicas.m'))
```

En [`series_basicas.m`](series_basicas.m), `qq` y `tseries` crean una serie
trimestral; `databank.fromCSV` lee el archivo del AR(1) como un `struct` de
series. `dbclip` recorta las fechas y `orderfields` fija el orden de columnas
antes de llamar a `struct2array`. Para campos `tseries`, el resultado es **otra
serie**, ahora multicolumna; `.Data` devuelve la matriz numérica con fechas por
fila y variables por columna.

Con un índice trimestral sintético, el script también muestra:

- **Tasas de variación:** `pct` para tasas porcentuales trimestrales e
  interanuales, `apct` para anualizar la tasa de un trimestre por composición,
  y `100*difflog` para expresar la diferencia logarítmica en escala porcentual.
- **Filtro Hodrick–Prescott:** `hpf` separa la tendencia y el ciclo con
  $\lambda=1600$ sobre una serie sin estacionalidad. El filtro bilateral usa
  toda la muestra y su estimación en los extremos puede revisarse al incorporar
  datos. No es un método de desestacionalización.
- **Desestacionalización:** en IRIS 20191112, `x12` llama al ejecutable
  **X-13ARIMA-SEATS** con X-11. Se usa el modo aditivo para comparar el índice
  original, el ajustado y el componente estacional, todos en puntos de índice.

Si solo quieres practicar las tasas o el filtro HP, ejecuta el script por
secciones. Para el último bloque, el binario X-13 que viene con IRIS debe poder
ejecutarse. En Linux, si aparece `Permission denied`, consulta `iris.root()`
en MATLAB y, en la terminal, habilita el permiso de ejecución del archivo
`+thirdparty/x13/x13asunix` en esa instalación (por ejemplo,
`chmod u+x '/ruta/a/IRIS/+thirdparty/x13/x13asunix'`).

## 2. AR(1) sin ecuación de medida: pronóstico libre

```matlab
run(fullfile(LECTURE_DIR, 'ar1', 'forecast_ar1.m'))
```

[`ar1/`](ar1/) contiene la [especificación](ar1/model_ar1.mod), la
[calibración](ar1/setparam_ar1.m), el [generador](ar1/generate_data_ar1.m)
y el [CSV](ar1/data/historia_ar1.csv). El modelo es
$x_t=x_{ss}+\rho(x_{t-1}-x_{ss})+w_t$. El script asigna parámetros, resuelve
el modelo lineal en IRIS y comprueba su estado estacionario. Usa el último
$x_t$ de la muestra y fija los choques futuros en cero. Comprueba el pronóstico
de ocho trimestres contra $x_{ss}+\rho^h(x_t-x_{ss})$.

## 3. AR(1) de inflación con IPC observable: plan de simulación

```matlab
run(fullfile(LECTURE_DIR, 'ar1_cpi', 'forecast_ar1_cpi.m'))
```

[`ar1_cpi/`](ar1_cpi/) contiene su propia
[especificación](ar1_cpi/model_ar1_cpi.mod),
[calibración](ar1_cpi/setparam_ar1_cpi.m),
[generador](ar1_cpi/generate_data_ar1_cpi.m) y
[CSV](ar1_cpi/data/historia_cpi.csv). El CSV trae solo `ln_cpi` ($100\log(IPC)$).
En el modelo, `m_ln_cpi = ln_cpi` es una ecuación de medida exacta; los dos
estados declarados son `ln_cpi` y `d4_ln_cpi`. La identidad de transición
calcula `d4_ln_cpi` como la diferencia de `ln_cpi` a cuatro trimestres, y el
AR(1) se aplica a esa inflación interanual, no al nivel de precios. Esta tasa
es $100\log(IPC_t/IPC_{t-4})$, no la variación porcentual exacta. Aunque la
inflación vuelve a su media sin nuevos choques, el IPC no vuelve a un nivel
fijo: la identidad conserva los niveles rezagados de cada trimestre del año.
IRIS 20191112 advierte que el modelo en niveles no es estacionario en primeras
diferencias: una diferencia trimestral no elimina las raíces unitarias
estacionales. El ejemplo comprueba que la senda de crecimiento balanceado
satisface las ecuaciones y que el pronóstico reproduce la identidad a cuatro
trimestres.

El script compara tres simulaciones, todas con la misma historia de partida:

| Escenario | Qué se fija | Qué calcula IRIS |
| --- | --- | --- |
| Libre | Choques cero | Inflación e IPC pronosticados |
| Choques prescritos | Choques en el primer y tercer trimestre del horizonte, cero en los demás | Inflación e IPC que resultan de esos choques |
| Metas de inflación | Inflación en esas dos fechas (`exogenize`) | Choques necesarios en esas fechas (`endogenize`) e IPC correspondiente |

Los valores se escriben en el databank y el plan indica qué variable o choque
queda fijado en cada fecha. En un plan nuevo los choques son exógenos por
construcción: `exogenize` los marca explícitamente en el segundo escenario,
pero el intercambio de papeles ocurre solo en el tercero. Los choques se
expresan en las unidades de `d4_ln_cpi`, no en desviaciones estándar.

## Regenerar los CSV

Ambos archivos se incluyen listos para usar. Cada generador reemplaza solo su
CSV y usa una semilla fija en un flujo local de números aleatorios.

```matlab
run(fullfile(LECTURE_DIR, 'ar1', 'generate_data_ar1.m'))
run(fullfile(LECTURE_DIR, 'ar1_cpi', 'generate_data_ar1_cpi.m'))
```

**Para practicar:** baja `rho` en un `setparam` y observa cómo cambia el
pronóstico libre sobre la misma historia. En el ejemplo del IPC, modifica
`SHOCK_VALUES` o `INFLATION_TARGETS` por separado y compara qué columnas de la
tabla cambian. Para mostrar el resultado en una gráfica, ejecuta
`plot(forecast_data.x)` después del AR(1) simple o
`plot(shock_forecast.d4_ln_cpi)` después del ejemplo de IPC.

## Material de la segunda sesión

[`day 2/`](day%202/) conserva los ejemplos previos de pronóstico, respuestas
al impulso y descomposiciones de choques y varianza. Usa su propio modelo
(`model_02.mod`) y sus propios datos; no es un requisito para los tres
primeros ejercicios.
