%% Resolver el modelo de IPC y simular escenarios con un plan
% Requiere IRIS inicializado y data/historia_cpi.csv. No usa variables previas.
% Deja el modelo, los planes, los databanks y la tabla en el workspace.

MODEL_DIR = fileparts(mfilename('fullpath'));
MODEL_PATH = fullfile(MODEL_DIR, 'model_ar1_cpi.mod');
CSV_PATH = fullfile(MODEL_DIR, 'data', 'historia_cpi.csv');

% Horizonte en trimestres y desplazamientos desde el primer trimestre.
HORIZON = 8;
ANCHOR_OFFSETS = [0, 2];

% Cada fila corresponde a una fecha de anclaje. Son unidades de 100 veces
% el cambio logarítmico del IPC, no múltiplos de una desviación estándar.
SHOCK_VALUES = [1; -0.5];

% El escenario inverso fija metas de inflación, no valores de los choques.
INFLATION_TARGETS = [5.0; 4.5];

% Tolerancia absoluta para comprobar las ecuaciones y los anclajes.
TOLERANCE = 1e-9;

%% Cargar el observable y reconstruir las condiciones iniciales
history = databank.fromCSV(CSV_PATH, 'NameRow=', 1, 'DateFormat=', 'YYYYFP');

% El CSV sigue la convención OSST (ln_cpi sin prefijo m_). Como la medida
% es exacta, el estado ln_cpi se observa y no hace falta filtro de Kalman.
history.m_ln_cpi = history.ln_cpi;
history.d4_ln_cpi = diff(history.ln_cpi, -4);

% Para pronosticar hacen falta cuatro niveles (t-3:t) y la inflación en t.
% Para calcular esa inflación a partir del CSV también necesitamos t-4.
last_date = history.ln_cpi.End;
assert(all(isfinite(history.ln_cpi((last_date-4):last_date))) ...
    && isfinite(history.d4_ln_cpi(last_date)), 'Falta historia para inicializar el modelo.');
forecast_dates = (last_date+1):(last_date+HORIZON);
anchor_dates = forecast_dates(1) + ANCHOR_OFFSETS;

%% Cargar, calibrar y resolver el modelo lineal
parameters = setparam_ar1_cpi();
model_object = model(MODEL_PATH, 'Linear=', true);
model_object = assign(model_object, parameters);
model_object = solve(model_object);
assert(beenSolved(model_object), 'IRIS no obtuvo una solución para el modelo de IPC.');
[model_object, steady_ok] = sstate(model_object);
assert(steady_ok && checkSteady(model_object), 'La senda de crecimiento balanceado no es válida.');

%% A. Pronóstico libre: choques nulos en todo el horizonte
free_input = history;
free_input.w_d4_ln_cpi = tseries(forecast_dates, 0);
free_forecast = simulate(model_object, free_input, forecast_dates, 'Anticipate=', false);

%% B. Anclar los choques a valores prescritos
% El databank contiene los valores; el plan indica qué se trata como dado.
% Un choque ya es exógeno por defecto, por lo que exogenize es explícito pero
% redundante en un plan nuevo. No se fija la trayectoria de inflación.
shock_input = free_input;
shock_input.w_d4_ln_cpi(anchor_dates) = SHOCK_VALUES;
shock_plan = plan(model_object, forecast_dates);
shock_plan = exogenize(shock_plan, anchor_dates, 'w_d4_ln_cpi');
shock_forecast = simulate(model_object, shock_input, forecast_dates, ...
    'Plan=', shock_plan, 'Anticipate=', false);

%% C. Invertir el modelo: anclar inflación y obtener los choques
% En las mismas fechas se exogeniza d4_ln_cpi y se endogeniza su choque.
% Fuera de esas fechas no hay metas y los choques permanecen en cero.
target_input = free_input;
target_input.d4_ln_cpi(forecast_dates) = free_forecast.d4_ln_cpi(forecast_dates);
target_input.d4_ln_cpi(anchor_dates) = INFLATION_TARGETS;
target_plan = plan(model_object, forecast_dates);
target_plan = exogenize(target_plan, anchor_dates, 'd4_ln_cpi');
target_plan = endogenize(target_plan, anchor_dates, 'w_d4_ln_cpi');
target_forecast = simulate(model_object, target_input, forecast_dates, ...
    'Plan=', target_plan, 'Anticipate=', false);

%% Verificar el anclaje, las ecuaciones y mostrar resultados
assert(max(abs(shock_forecast.w_d4_ln_cpi(forecast_dates) ...
    - shock_input.w_d4_ln_cpi(forecast_dates))) < TOLERANCE, ...
    'La simulación no respetó los choques prescritos.');
assert(max(abs(target_forecast.d4_ln_cpi(anchor_dates) - INFLATION_TARGETS)) < TOLERANCE, ...
    'El escenario inverso no alcanzó las metas de inflación.');

% El caso libre y el anclado parten de la misma historia. Su diferencia en
% inflación es un AR(1) cuya única entrada son los choques prescritos.
inflation_gap = shock_forecast.d4_ln_cpi(forecast_dates) ...
    - free_forecast.d4_ln_cpi(forecast_dates);
expected_gap = filter(1, [1, -parameters.rho], shock_input.w_d4_ln_cpi(forecast_dates));
assert(max(abs(inflation_gap - expected_gap)) < TOLERANCE, ...
    'El efecto de los choques sobre la inflación no coincide con el AR(1).');

% Usamos las fechas para leer el nivel y sus rezagos, y verificamos la medida.
log_cpi = target_forecast.ln_cpi(forecast_dates);
inflation = target_forecast.d4_ln_cpi(forecast_dates);
assert(max(abs(log_cpi - target_forecast.ln_cpi(forecast_dates-4) - inflation)) < TOLERANCE ...
    && max(abs(target_forecast.m_ln_cpi(forecast_dates) - log_cpi)) < TOLERANCE, ...
    'Falló la identidad interanual o la ecuación de medida.');

date_labels = dat2str(forecast_dates);
forecast_table = table(free_forecast.d4_ln_cpi(forecast_dates), ...
    shock_forecast.d4_ln_cpi(forecast_dates), target_forecast.d4_ln_cpi(forecast_dates), ...
    shock_forecast.w_d4_ln_cpi(forecast_dates), target_forecast.w_d4_ln_cpi(forecast_dates), ...
    'VariableNames', {'inflacion_libre', 'inflacion_con_choques', 'inflacion_con_metas', ...
    'choque_prescrito', 'choque_calculado'}, 'RowNames', date_labels(:));
disp(forecast_table);
