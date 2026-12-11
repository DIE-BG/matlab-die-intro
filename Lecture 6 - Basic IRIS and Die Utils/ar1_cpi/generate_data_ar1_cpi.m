%% Generar y guardar una historia sintética del IPC trimestral
% Requiere IRIS inicializado. No usa variables previas del workspace.
% Crea o reemplaza data/historia_cpi.csv. Solo guarda el observable ln_cpi.

MODEL_DIR = fileparts(mfilename('fullpath'));
DATA_DIR = fullfile(MODEL_DIR, 'data');
CSV_PATH = fullfile(DATA_DIR, 'historia_cpi.csv');

% Muestra trimestral; se necesitan cuatro niveles para iniciar la recursión.
HISTORY_DATES = qq(2014, 1):qq(2023, 4);

% El índice vale 100 al inicio. La semilla controla los choques de inflación
% a partir del quinto dato; el generador local no cambia rng.
CPI_BASE = 100;
SEED = 2025;

parameters = setparam_ar1_cpi();
shock_stream = RandStream('mt19937ar', 'Seed', SEED);
shocks = parameters.std_w_d4_ln_cpi * randn(shock_stream, numel(HISTORY_DATES)-4, 1);
log_cpi_values = zeros(numel(HISTORY_DATES), 1);

% Los primeros cuatro niveles siguen la senda de referencia: d4_ln_cpi_ss/4
% por trimestre. La inflación en t=4 se fija en su media para generar t=5;
% esa inflación inicial no se observa en el CSV (no hay dato en t=0).
log_cpi_values(1:4) = 100*log(CPI_BASE) + (0:3).' * parameters.d4_ln_cpi_ss/4;
previous_inflation = parameters.d4_ln_cpi_ss;
for date_index = 5:numel(HISTORY_DATES)
    inflation = parameters.d4_ln_cpi_ss ...
        + parameters.rho * (previous_inflation - parameters.d4_ln_cpi_ss) ...
        + shocks(date_index-4);
    log_cpi_values(date_index) = log_cpi_values(date_index-4) + inflation;
    previous_inflation = inflation;
end

%% Exportar el nivel logarítmico, no la inflación ni los choques
history = struct('ln_cpi', tseries(HISTORY_DATES, log_cpi_values));
if ~isfolder(DATA_DIR)
    mkdir(DATA_DIR);
end

databank.toCSV(history, CSV_PATH, HISTORY_DATES, 'VariablesHeader=', 'Fecha', ...
    'Class=', false, 'Comment=', false, 'Format=', '%.17g');
fprintf('Historia del IPC guardada en %s\n', CSV_PATH);
