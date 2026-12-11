%% Generar y guardar la historia sintética del AR(1)
% Requiere IRIS inicializado. No usa variables previas del workspace.
% Crea o reemplaza únicamente data/historia_ar1.csv junto a este script.

MODEL_DIR = fileparts(mfilename('fullpath'));
DATA_DIR = fullfile(MODEL_DIR, 'data');
CSV_PATH = fullfile(DATA_DIR, 'historia_ar1.csv');

% Muestra trimestral de 40 observaciones. La calibración no se estima.
HISTORY_DATES = qq(2014, 1):qq(2023, 4);

% Semilla de las innovaciones gaussianas; el flujo local no cambia rng.
SEED = 2024;

parameters = setparam_ar1();
shock_stream = RandStream('mt19937ar', 'Seed', SEED);
shocks = parameters.std_w_x * randn(shock_stream, numel(HISTORY_DATES), 1);
x_values = zeros(numel(HISTORY_DATES), 1);

% El valor anterior a la primera observación se fija en la media del AR(1).
previous_x = parameters.x_ss;
for date_index = 1:numel(HISTORY_DATES)
    x_values(date_index) = parameters.x_ss ...
        + parameters.rho * (previous_x - parameters.x_ss) + shocks(date_index);
    previous_x = x_values(date_index);
end

%% Exportar las series con fechas IRIS
history = struct('x', tseries(HISTORY_DATES, x_values), ...
    'w_x', tseries(HISTORY_DATES, shocks));
if ~isfolder(DATA_DIR)
    mkdir(DATA_DIR);
end

% Sin filas de metadatos: encabezado, fechas YYYYQq y valores numéricos.
databank.toCSV(history, CSV_PATH, HISTORY_DATES, 'VariablesHeader=', 'Fecha', ...
    'Class=', false, 'Comment=', false, 'Format=', '%.17g');
fprintf('Historia AR(1) guardada en %s\n', CSV_PATH);
