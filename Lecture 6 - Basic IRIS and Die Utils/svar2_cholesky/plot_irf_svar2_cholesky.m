%% Calibrar y graficar las IRF de un SVAR(1) bivariado
% Requiere MATLAB R2019b o posterior para tiledlayout e IRIS 20191112.
% Ejecutar después de irisstartup. No requiere CSV ni variables previas.
% Deja el modelo resuelto, la matriz de respuestas y la figura en el workspace.

MODEL_DIR = fileparts(mfilename('fullpath'));
MODEL_PATH = fullfile(MODEL_DIR, 'model_svar2_cholesky.mod');

% Horizonte cero = trimestre del choque; 20 trimestres adicionales.
HORIZONS = 0:20;
IMPACT_DATE = qq(2024, 1);

% Orden único para las filas del VAR y las columnas de la matriz de impacto.
RESPONSE_NAMES = {'d4_ln_cpi_star', 'i_star'};
SHOCK_NAMES = {'w_d4_ln_cpi_star', 'w_i_star'};
RESPONSE_LABELS = {'Inflación interanual', 'Tasa de política'};
SHOCK_LABELS = {'Choque de inflación', 'Choque de política'};
RESPONSE_UNITS = {'Puntos logarítmicos × 100', 'Puntos porcentuales'};
TOLERANCE = 1e-9;

%% Cargar la especificación, asignar parámetros y resolver
[parameters, calibration] = setparam_svar2_cholesky();
model_object = model(MODEL_PATH, 'Linear=', true);
model_object = assign(model_object, parameters);
model_object = solve(model_object, 'Error=', true);
assert(beenSolved(model_object), 'IRIS no obtuvo una solución para el SVAR.');

% El nivel de precios sigue una senda de referencia con crecimiento y
% raíces unitarias estacionales. La advertencia de sstate es esperada;
% checkSteady comprueba las ecuaciones de la senda de referencia.
[model_object, steady_ok] = sstate(model_object);
assert(steady_ok && checkSteady(model_object), 'La senda de referencia no satisface el modelo.');

%% Simular una referencia sin choques y un impulso por separado
% steadydb crea los valores de la senda y los rezagos iniciales necesarios.
% Las fechas IRIS sirven para simular y extraer datos; la gráfica usa h.
simulation_dates = IMPACT_DATE + HORIZONS;
baseline_input = steadydb(model_object, simulation_dates);
baseline = simulate(model_object, baseline_input, simulation_dates, 'Anticipate=', false);

% irf_values: horizonte × variable de respuesta × choque estructural.
irf_values = zeros(numel(HORIZONS), numel(RESPONSE_NAMES), numel(SHOCK_NAMES));
shock_simulations = cell(1, numel(SHOCK_NAMES));
for shock_index = 1:numel(SHOCK_NAMES)
    shock_name = SHOCK_NAMES{shock_index};
    shock_input = baseline_input;
    shock_input.(shock_name)(IMPACT_DATE) = parameters.(['std_', shock_name]);
    shock_simulations{shock_index} = simulate(model_object, shock_input, ...
        simulation_dates, 'Anticipate=', false);

    % Extraemos por fecha para no confundir rezagos iniciales con impacto.
    for response_index = 1:numel(RESPONSE_NAMES)
        response_name = RESPONSE_NAMES{response_index};
        irf_values(:, response_index, shock_index) = ...
            shock_simulations{shock_index}.(response_name)(simulation_dates) ...
            - baseline.(response_name)(simulation_dates);
    end
end

%% Comprobar la identificación y la propagación de los impulsos
% Cada matriz de impacto a horizonte h es A1^h*P: filas = respuestas,
% columnas = choques. El impacto contemporáneo (h=0) debe ser P.
expected_impact = calibration.P;
for horizon_index = 1:numel(HORIZONS)
    simulated_impact = squeeze(irf_values(horizon_index, :, :));
    assert(norm(simulated_impact - expected_impact, 'inf') < TOLERANCE, ...
        'La IRF de IRIS no coincide con A1^h*P en h=%d.', HORIZONS(horizon_index));
    expected_impact = calibration.A1 * expected_impact;
end

%% Graficar: una fila por variable y una columna por choque
irf_figure = figure('Name', 'IRF del SVAR bivariado', 'Color', 'white', ...
    'Position', [100, 100, 960, 640]);
irf_layout = tiledlayout(irf_figure, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(irf_layout, 'SVAR(1) de Cholesky: respuestas a choques de una desviación estándar');
for response_index = 1:numel(RESPONSE_NAMES)
    for shock_index = 1:numel(SHOCK_NAMES)
        irf_axes = nexttile(irf_layout);
        plot(irf_axes, HORIZONS, irf_values(:, response_index, shock_index), ...
            '-o', 'LineWidth', 1.5, 'MarkerIndices', 1:4:numel(HORIZONS));
        yline(irf_axes, 0, '--', 'Color', [0.45, 0.45, 0.45]);
        title(irf_axes, sprintf('%s | %s', RESPONSE_LABELS{response_index}, SHOCK_LABELS{shock_index}));
        ylabel(irf_axes, RESPONSE_UNITS{response_index});
        xlim(irf_axes, [HORIZONS(1), HORIZONS(end)]);
        xticks(irf_axes, HORIZONS(1):4:HORIZONS(end));
        grid(irf_axes, 'on');
    end
end
xlabel(irf_layout, 'Trimestres desde el choque (0 = impacto)');
