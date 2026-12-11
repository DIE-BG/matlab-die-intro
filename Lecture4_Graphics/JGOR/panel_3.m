%{
Este tipo de gráficas contienen una tabla en la parte inferior que muestra
la información de los últimos meses o trimestres para datos históricos y
para proyecciones una ventana de tiempo razonable (por lo generar el último
datos observado más 8 trimestres de pronósticos).
%}
%% 0. Añadir IRIS y +Sim al path, cargar el modelo
%rutaSIM: addpath  /home/rubilin/Documents/TrabajoBANGUAT/matlab-die-intro/Lecture4_Graphics
%rutaIRIS: addpath /home/rubilin/Software/IRIS_20191112

model_struct = load('MODEL-2024-05.mat');
MODEL = model_struct.MODEL;

%% 1. Inicializar la figura
% Carga el modelo solo si todavía no existe en el workspace
if ~exist('MODEL', 'var')
    model_struct = load('MODEL-2024-05.mat');
    MODEL = model_struct.MODEL;
end

% Inicializamos la gráfica
figure;
set( ...
    gcf, ...
    'defaultaxesfontsize',12, ...
    'Position', [1 42.0182 1417.1 976.73] ...  % Casi pantalla completa
    );

% Panel contenedor que ocupa toda la figura
main_p = uipanel('Units','normalized');

%% 2. Panel de la gráfica (parte superior)
if ~exist('MODEL', 'var')
    model_struct = load('MODEL-2024-05.mat');
    MODEL = model_struct.MODEL;
end

% Figura y panel principal (igual que la sección 1)
figure;
set(gcf, 'defaultaxesfontsize', 12, 'Position', [1 42.0182 1417.1 976.73]);
main_p = uipanel('Units','normalized');

% ----- Panel de gráfica -----
plot_p = uipanel( ...
    main_p, ...                         % Va dentro del panel principal
    'Position', [0, 1 - 0.8, 1, 0.8], ...  % [x y ancho alto]: empieza en 0.2 y mide 0.8
    'BackgroundColor', [1, 1, 1] ...    % Fondo blanco
    );

% Ejes dentro del panel, con márgenes para etiquetas y título
ax = axes(plot_p, 'Units','normalized' ,'Position', [0.1 0.1 0.85 0.8]);

%% 3. Panel de la tabla (parte inferior)
if ~exist('MODEL', 'var')
    model_struct = load('MODEL-2024-05.mat');
    MODEL = model_struct.MODEL;
end

% Figura y panel de gráfica (igual que las secciones 1 y 2)
figure;
set(gcf, 'defaultaxesfontsize', 12, 'Position', [1 42.0182 1417.1 976.73]);
main_p = uipanel('Units','normalized');
plot_p = uipanel(main_p, 'Position', [0, 0.2, 1, 0.8], 'BackgroundColor', [1, 1, 1]);
ax = axes(plot_p, 'Units','normalized' ,'Position', [0.1 0.1 0.85 0.8]);

% ----- Panel de tabla -----
table_p = uipanel( ...
    main_p, ...
    'Position', [0, 1 - 0.8 - 0.20, 1, 0.20], ...  % Empieza en 0 y mide 0.2
    'BackgroundColor', [1, 1, 1]);

% Datos de la tabla: una columna por serie, una fila por fecha (dic-2023 a abr-2024)
data_table = [];
data_table(:, 1) = MODEL.PreProc.monthly.ln_ipei_mm(mm(2023,12):mm(2024,4));
data_table(:, 2) = MODEL.PreProc.monthly.ln_ipei_mm(mm(2023,12):mm(2024,4));

% Color del texto de cada serie en la tabla (RGB): rojo, azul
% NOTA: las líneas se colorean azul y rojo; conviene usar
% el mismo orden para que cada fila coincida con su línea.
text_Color = [[1 0 0]; [0 0 1]];

% NOTA: en esta carpeta el paquete se llama +Sim, por lo que la llamada
% debería ser Sim.scripts.plot_data_table
Sim.scripts.plot_data_table( ...
    mm(2023,12):mm(2024,4), ...         % Rango de fechas (columnas de la tabla)
    data_table, ...                     % Datos (una columna por serie)
    'Parent', table_p, ...              % Dibuja la tabla en el panel inferior
    'SeriesNames', {'SVAR50IPEI Abr 2024', 'SVAR50IPEI Abr 2024'},... % Nombre de cada fila
    'TextColor', text_Color, ...
    'ColNameWidth', 0.23, ...           % Ancho de la columna de nombres
    'FontSize', 11 ...
    );

%% 4. Graficar en los ejes del panel superior
if ~exist('MODEL', 'var')
    model_struct = load('MODEL-2024-05.mat');
    MODEL = model_struct.MODEL;
end

% Figura, paneles y tabla (igual que las secciones 1 a 3)
figure;
set(gcf, 'defaultaxesfontsize', 12, 'Position', [1 42.0182 1417.1 976.73]);
main_p = uipanel('Units','normalized');
plot_p = uipanel(main_p, 'Position', [0, 0.2, 1, 0.8], 'BackgroundColor', [1, 1, 1]);
ax = axes(plot_p, 'Units','normalized' ,'Position', [0.1 0.1 0.85 0.8]);
table_p = uipanel(main_p, 'Position', [0, 0, 1, 0.2], 'BackgroundColor', [1, 1, 1]);
data_table = [];
data_table(:, 1) = MODEL.PreProc.monthly.ln_ipei_mm(mm(2023,12):mm(2024,4));
data_table(:, 2) = MODEL.PreProc.monthly.ln_ipei_mm(mm(2023,12):mm(2024,4));
Sim.scripts.plot_data_table(mm(2023,12):mm(2024,4), data_table, ...
    'Parent', table_p, ...
    'SeriesNames', {'SVAR50IPEI Abr 2024', 'SVAR50IPEI Abr 2024'}, ...
    'TextColor', [[1,0, 0]; [0 0 1]], 'ColNameWidth', 0.23, 'FontSize', 11);

% ----- Gráfica -----
% plot_data_table apaga los ejes (axis off); aquí se vuelven a encender
axis on;

% plt guarda un "handle" por línea, para cambiar sus propiedades después
plt = plot([MODEL.PreProc.monthly.ln_ipei_mm,...
    MODEL.PreProc.monthly.ln_ipei_mm],...
    'Marker', '.', ...
    'MarkerSize', 17, ...
    'LineWidth', 1.25);

legend({'SVAR50IPEI Abr 2024', 'SVAR50IPEI Abr 2024'},...
    'Location', 'Best');

% Colors
% corr actual
set(plt(1), 'color', [0 0 1]);          % Línea 1: azul
% corr ant
set(plt(2), 'color', [1 0 0]);          % Línea 2: roja

% title(título, subtítulo): el subtítulo muestra el rango de fechas
title('Índice de Precios de Importaciones EEUU',...
    strcat(dat2char(mm(2005, 1)),...
    '-',dat2char(mm(2024, 8))));


%% 5. Anotaciones con Sim.scripts.die_anotaciones
% die_anotaciones(posX, posY, textos, ...) dibuja una flecha con texto que
% señala cada punto (posX(i), posY(i)) de la gráfica.
%
% Importante:
%  - Se llama al FINAL, cuando la gráfica ya tiene sus límites definitivos,
%    porque convierte las coordenadas de los datos a posiciones de la
%    ventana usando XLim, YLim y Position de los ejes activos (gca).
%  - 'Container' debe ser el panel donde están los ejes (plot_p). Si se deja
%    el valor por defecto (gcf), las flechas quedan desplazadas porque la
%    posición de los ejes es relativa al panel, no a la figura.
if ~exist('MODEL', 'var')
    model_struct = load('MODEL-2024-05.mat');
    MODEL = model_struct.MODEL;
end

% Gráfica completa con tabla (igual que las secciones 1 a 4)
figure;
set(gcf, 'defaultaxesfontsize', 12, 'Position', [1 42.0182 1417.1 976.73]);
main_p = uipanel('Units','normalized');
plot_p = uipanel(main_p, 'Position', [0, 0.2, 1, 0.8], 'BackgroundColor', [1, 1, 1]);
ax = axes(plot_p, 'Units','normalized' ,'Position', [0.1 0.1 0.85 0.8]);
table_p = uipanel(main_p, 'Position', [0, 0, 1, 0.2], 'BackgroundColor', [1, 1, 1]);
data_table = [];
data_table(:, 1) = MODEL.PreProc.monthly.ln_ipei_mm(mm(2023,12):mm(2024,4));
data_table(:, 2) = MODEL.PreProc.monthly.ln_ipei_mm(mm(2023,12):mm(2024,4));
Sim.scripts.plot_data_table(mm(2023,12):mm(2024,4), data_table, ...
    'Parent', table_p, ...
    'SeriesNames', {'SVAR50IPEI Abr 2024', 'SVAR50IPEI Abr 2024'}, ...
    'TextColor', [[1 0 0]; [0 0 1]], 'ColNameWidth', 0.23, 'FontSize', 11);
axis on;
plt = plot([MODEL.PreProc.monthly.ln_ipei_mm, MODEL.PreProc.monthly.ln_ipei_mm], ...
    'Marker', '.', 'MarkerSize', 17, 'LineWidth', 1.25);
legend({'SVAR50IPEI Abr 2024', 'SVAR50IPEI Abr 2024'}, 'Location', 'Best');
set(plt(1), 'color', [0 0 1]);
set(plt(2), 'color', [1 0 0]);
title('Índice de Precios de Importaciones EEUU', ...
    strcat(dat2char(mm(2005, 1)), '-', dat2char(mm(2024, 8))));

% ----- Anotaciones -----
% Fechas a anotar: los últimos 3 meses de la tabla
rango_anot = mm(2024,2):mm(2024,4);

% Valores de la serie en esas fechas (vector numérico)
serie = MODEL.PreProc.monthly.ln_ipei_mm;
val_anot = serie(rango_anot);

% Posición X de cada fecha en el eje.
rng_total = get(serie, 'range');           % Todas las fechas de la serie
idx_anot  = find(ismember( ...             % Posición de rango_anot dentro de rng_total
    round(dat2dec(rng_total)*1e4), round(dat2dec(rango_anot)*1e4)));
x_data = get(plt(1), 'XData');             % Coordenadas X de la línea 1
x_anot = x_data(idx_anot);

% Anotaciones del corrimiento actual (azul, flecha desde arriba)
Sim.scripts.die_anotaciones( ...
    x_anot, ...                            % X: coordenada de cada fecha en el eje
    val_anot, ...                          % Y: valor de cada punto
    string(num2str(val_anot, '%0.2f')), ...% Texto: el valor con 2 decimales
    'Container', plot_p, ...               % Panel que contiene los ejes
    'Color', 'b', ...                      % Mismo color que la línea 1
    'FontSize', 10 ...
    );

% Anotaciones del corrimiento anterior (rojo, flecha desde abajo)
% 'IsAnt', true coloca el texto debajo del punto para que no se encime
% con las anotaciones del corrimiento actual.
Sim.scripts.die_anotaciones( ...
    x_anot, ...
    val_anot, ...
    string(num2str(val_anot, '%0.2f')), ...
    'Container', plot_p, ...
    'Color', 'r', ...                      % Mismo color que la línea 2
    'IsAnt', true ...
    );

%% 6. Pausar y guardar con Sim.scripts.pausaGuarda
% pausaGuarda(nombre_archivo) hace dos cosas:
%   1. Muestra un mensaje y DETIENE el script hasta presionar OK. Mientras
%      tanto se puede modificar la gráfica.
%   2. Al presionar OK guarda la gráfica y cierra TODAS las figuras.

if ~exist('MODEL', 'var')
    model_struct = load('MODEL-2024-05.mat');
    MODEL = model_struct.MODEL;
end

% Gráfica simple
figure;
set(gcf, 'defaultaxesfontsize', 12, 'Position', [350 120 1200 700]);

serie = MODEL.PreProc.monthly.ln_ipei_mm;
plt = plot(serie, 'Color', [0 0 1], ...
    'Marker', '.', 'MarkerSize', 17, 'LineWidth', 1.25);
legend({'SVAR50IPEI Abr 2024'}, 'Location', 'Best');
title('Índice de Precios de Importaciones EEUU');

% Anotaciones en los últimos 3 meses (igual que la sección 5).
% Sin paneles, el 'Container' por defecto (la figura) es el correcto.
rango_anot = mm(2024,2):mm(2024,4);
val_anot = serie(rango_anot);
rng_total = get(serie, 'range');
idx_anot  = find(ismember( ...
    round(dat2dec(rng_total)*1e4), round(dat2dec(rango_anot)*1e4)));
x_data = get(plt, 'XData');
x_anot = x_data(idx_anot);
Sim.scripts.die_anotaciones(x_anot, val_anot, ...
    string(num2str(val_anot, '%0.2f')), 'Color', 'r', 'FontSize', 10);

% Modo de edición: permite mover las anotaciones
plotedit(gcf, 'on');

% Pausa y guarda. La extensión del nombre define el formato (.png, .pdf,
% .fig);
Sim.scripts.pausaGuarda('ipei_3.png');

