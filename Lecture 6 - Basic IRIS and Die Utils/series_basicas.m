%% Series trimestrales y databanks en IRIS
% Requiere IRIS 20191112 inicializado. No usa variables previas del workspace.
% Lee el CSV sintético de ar1/ y deja las series y la matriz en el workspace.
% Incluye tasas de variación, filtro HP y ajuste estacional con X-13.
% Solo la última sección requiere que IRIS pueda ejecutar X-13.

% El CSV incluido también se puede regenerar con ar1/generate_data_ar1.m.
LECTURE_DIR = fileparts(mfilename('fullpath'));
CSV_PATH = fullfile(LECTURE_DIR, 'ar1', 'data', 'historia_ar1.csv');

%% Crear, consultar y desplazar una serie
% qq(año, trimestre) construye una fecha IRIS; : genera fechas consecutivas.
% explicar datos con otra periodicidad...
DEMO_DATES = qq(2023, 1):qq(2023, 4);

% Una fila por trimestre. Los valores son de un índice sintético.
index_series = tseries(DEMO_DATES, [100; 101; 103; 102]);

% Los paréntesis con una fecha IRIS devuelven el dato numérico de ese período.
second_quarter = index_series(qq(2023, 2));

% diff(serie) calcula x(t) - x(t-1); se pierde el primer trimestre.
quarterly_change = diff(index_series);
disp(quarterly_change);

%% Importar el CSV como un struct de series
% La primera fila contiene nombres y la primera columna contiene fechas YYYYQq.
history = databank.fromCSV(CSV_PATH, 'NameRow=', 1, 'DateFormat=', 'YYYYFP');
disp(fieldnames(history));

%% Alinear fechas y controlar el orden de las columnas
% Elegimos un año común y un orden distinto al del CSV (choque, luego serie).
COLUMN_NAMES = {'w_x', 'x'};
window_dates = (history.x.End-3):history.x.End;
selected_series = struct('x', history.x, 'w_x', history.w_x);
selected_series = orderfields(dbclip(selected_series, window_dates), COLUMN_NAMES);

% struct2array concatena por orden de campos. Con tseries devuelve una
% serie multicolumna alineada por fecha; .Data extrae la matriz de doubles.
combined_series = struct2array(selected_series);
numeric_matrix = combined_series.Data;
assert(isa(combined_series, 'tseries') && isequal(size(numeric_matrix), [4, 2]), ...
    'Se esperaba una tseries de cuatro trimestres y dos columnas.');
% Range es columna en tseries; normalizamos la forma al comparar fechas.
assert(isequal(combined_series.Range(:), window_dates(:)) ...
    && isequal(numeric_matrix, [history.w_x(window_dates), history.x(window_dates)]), ...
    'Las fechas o el orden de las columnas no coinciden con el databank.');

% Desde aquí la matriz se indexa por número de fila, no por fecha IRIS.
last_row = numeric_matrix(end, :);
date_labels = dat2str(window_dates);
display_table = array2table(numeric_matrix, 'VariableNames', COLUMN_NAMES, ...
    'RowNames', date_labels(:));
disp(display_table);

%% Tasas de variación de un índice trimestral
% Usamos 20 años completos para poder estimar el patrón de cada trimestre.
INDEX_DATES = qq(2004, 1):qq(2023, 4);

% Efectos estacionales aditivos en puntos de índice, ordenados de T1 a T4.
SEASONAL_PATTERN = [-6; 2; -4; 8];

period_index = (0:numel(INDEX_DATES)-1).';
nonseasonal_values = 100 + 0.5*period_index ...
    + 2*sin(2*pi*period_index/20) + 0.7*sin(2*pi*period_index/7);
seasonal_values = repmat(SEASONAL_PATTERN, numel(INDEX_DATES)/4, 1);
nonseasonal_index = tseries(INDEX_DATES, nonseasonal_values);
simulated_seasonal = tseries(INDEX_DATES, seasonal_values);
observed_index = nonseasonal_index + simulated_seasonal;

% pct(x,-1) calcula 100*(x(t)/x(t-1)-1). Con 'yoy' IRIS toma el rezago -4
% para datos trimestrales y compara con el mismo trimestre del año anterior.
qoq_pct = pct(observed_index, -1);
yoy_pct = pct(observed_index, 'yoy');

% apct(x,-1) repite por composición el crecimiento de un trimestre cuatro
% veces: 100*((x(t)/x(t-1))^4-1). No es el crecimiento interanual observado.
% Una tasa trimestral de datos sin ajustar puede reflejar estacionalidad.
annualized_qoq_pct = apct(observed_index, -1);

% Para un índice positivo, 100 veces la diferencia de logaritmos es una
% aproximación a la tasa porcentual exacta, no la misma transformación.
yoy_log_change = 100*difflog(observed_index, -4);

summary_dates = (INDEX_DATES(end)-3):INDEX_DATES(end);
summary_labels = dat2str(summary_dates);
growth_table = table(qoq_pct(summary_dates), yoy_pct(summary_dates), ...
    annualized_qoq_pct(summary_dates), yoy_log_change(summary_dates), ...
    'VariableNames', {'trimestral_pct', 'interanual_pct', 'trimestral_anualizada_pct', 'interanual_log_x100'}, ...
    'RowNames', summary_labels(:));
disp(growth_table);

%% Filtro Hodrick-Prescott: tendencia y ciclo
% Usamos la serie antes de agregar el patrón estacional. HP extrae una
% tendencia suave; no elimina por sí mismo los efectos de cada trimestre.
% Lambda = 1600 es la elección convencional para una serie trimestral.
HP_LAMBDA = 1600;

% InfoSet = 2 usa toda la muestra, con datos previos y posteriores cuando
% están disponibles. El ciclo es nivel menos tendencia, en puntos de índice.
[hp_trend, hp_cycle] = hpf(nonseasonal_index, 'Lambda=', HP_LAMBDA, 'InfoSet=', 2);
hp_table = table(nonseasonal_index(summary_dates), hp_trend(summary_dates), hp_cycle(summary_dates), ...
    'VariableNames', {'nivel_sin_estacionalidad', 'tendencia_hp', 'ciclo_hp'}, ...
    'RowNames', summary_labels(:));
disp(hp_table);

%% Desestacionalización: X-13ARIMA-SEATS mediante x12
% En esta versión de IRIS, x12 usa el ejecutable X-13 con X-11. El modo
% aditivo corresponde al diseño: índice observado = ajustado + estacional.
% 'SA' devuelve el índice ajustado y 'SF' el componente estacional estimado.
% @tempname evita dejar los archivos de trabajo de X-13 en la lección.
[adjusted_index, estimated_seasonal] = x12(observed_index, 'Mode=', 'add', ...
    'Output=', {'SA', 'SF'}, 'TempDir=', @tempname, 'CleanUp=', true);
assert(all(isfinite(adjusted_index(INDEX_DATES))) && all(isfinite(estimated_seasonal(INDEX_DATES))), ...
    'X-13 no devolvió observaciones válidas en toda la muestra. Revisa su salida y el README.');

% El nivel ajustado conserva tendencia, ciclo e irregularidad; no es la
% tendencia HP. Aquí conocemos el efecto estacional simulado y podemos
% compararlo con el que estima X-13. En datos reales no se observa.
seasonal_table = table(observed_index(summary_dates), adjusted_index(summary_dates), ...
    estimated_seasonal(summary_dates), simulated_seasonal(summary_dates), ...
    'VariableNames', {'indice_observado', 'indice_ajustado', 'estacional_estimado', 'estacional_simulado'}, ...
    'RowNames', summary_labels(:));
disp(seasonal_table);
