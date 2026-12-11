%% Resolver un AR(1) y calcular su pronóstico libre
% Requiere IRIS inicializado y data/historia_ar1.csv. No usa variables previas.
% Deja en el workspace el modelo resuelto, el databank y la tabla de pronóstico.

MODEL_DIR = fileparts(mfilename('fullpath'));
MODEL_PATH = fullfile(MODEL_DIR, 'model_ar1.mod');
CSV_PATH = fullfile(MODEL_DIR, 'data', 'historia_ar1.csv');

% Horizonte de pronóstico medido en trimestres, después del último dato.
HORIZON = 8;

%% Cargar historia, calibrar y resolver
history = databank.fromCSV(CSV_PATH, 'NameRow=', 1, 'DateFormat=', 'YYYYFP');

% setparam_ar1 devuelve la calibración. assign copia sus campos al modelo;
% solve obtiene la solución dinámica y sstate calcula el estado estacionario.
parameters = setparam_ar1();
model_object = model(MODEL_PATH, 'Linear=', true);
model_object = assign(model_object, parameters);
model_object = solve(model_object);
assert(beenSolved(model_object), 'IRIS no obtuvo una solución para el AR(1).');
[model_object, steady_ok] = sstate(model_object);
assert(steady_ok && checkSteady(model_object), 'El estado estacionario no es válido.');

%% Pronosticar sin choques futuros
% El AR(1) necesita solo el último x observado. Los choques históricos
% explican esa historia, pero no se extrapolan al horizonte de pronóstico.
last_date = history.x.End;
last_x = history.x(last_date);
assert(isscalar(last_x) && isfinite(last_x), 'Falta el valor inicial de x.');
forecast_dates = (last_date+1):(last_date+HORIZON);
forecast_data = simulate(model_object, struct('x', history.x), forecast_dates, ...
    'IgnoreShocks=', true);

%% Validar con la fórmula cerrada y mostrar resultados
% Se usan subíndices de fecha: simulate también devuelve rezagos iniciales.
forecast_values = forecast_data.x(forecast_dates);
expected_values = parameters.x_ss + (last_x - parameters.x_ss) ...
    * parameters.rho.^(1:HORIZON).';
assert(isequal(size(forecast_values), [HORIZON, 1]) ...
    && max(abs(forecast_values - expected_values)) < 1e-10, ...
    'El pronóstico de IRIS no coincide con la solución analítica del AR(1).');

date_labels = dat2str(forecast_dates);
forecast_table = table(forecast_values, 'VariableNames', {'x_libre'}, ...
    'RowNames', date_labels(:));
disp(forecast_table);
