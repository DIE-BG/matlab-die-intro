%{
Este tipo de gráficas contienen una tabla en la parte inferior que muestra
la información de los últimos meses o trimestres para datos históricos y
para proyecciones una ventana de tiempo razonable (por lo generar el último
datos observado más 8 trimestres de pronósticos).

Requisitos antes de ejecutar:
  - IRIS en el path (funciones mm y dat2char).
  - Cargar el modelo: load('MODEL-2024-05.mat')  -> crea la variable MODEL.
  - La carpeta "Lecture4 _ Graphics" en el path, para encontrar el
    paquete +Sim (función Sim.scripts.plot_data_table).

Estructura de la figura (unidades normalizadas, 0 = abajo, 1 = arriba):
  +--------------------------------+  1.0
  |  plot_p: gráfica (80 %)        |
  +--------------------------------+  0.2
  |  table_p: tabla de datos (20 %)|
  +--------------------------------+  0.0
%}

%% 1. Inicializar la figura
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
% ----- Panel de gráfica -----
plot_p = uipanel( ...
    main_p, ...                         % Va dentro del panel principal
    'Position', [0, 1 - 0.8, 1, 0.8], ...  % [x y ancho alto]: empieza en 0.2 y mide 0.8
    'BackgroundColor', [1, 1, 1] ...    % Fondo blanco
    );

% Ejes dentro del panel, con márgenes para etiquetas y título
ax = axes(plot_p, 'Units','normalized' ,'Position', [0.1 0.1 0.85 0.8]);

%% 3. Panel de la tabla (parte inferior)
% panel
table_p = uipanel( ...
    main_p, ...
    'Position', [0, 1 - 0.8 - 0.20, 1, 0.20], ...  % Empieza en 0 y mide 0.2
    'BackgroundColor', [1, 1, 1]);

% Datos de la tabla: una columna por serie, una fila por fecha (dic-2023 a abr-2024)
data_table = [];
data_table(:, 1) = MODEL.PreProc.monthly.ln_ipei_mm(mm(2023,12):mm(2024,4));
data_table(:, 2) = MODEL.PreProc.monthly.ln_ipei_mm(mm(2023,12):mm(2024,4));

% Color del texto de cada serie en la tabla (RGB): rojo, azul
% NOTA: las líneas se colorean azul y rojo (ver sección 4); conviene usar
% el mismo orden para que cada fila coincida con su línea.
text_Color = [[1 0 0]; [0 0 1]];

% NOTA: en esta carpeta el paquete se llama +Sim, por lo que la llamada
% debería ser Sim.scripts.plot_data_table (SimTools es el nombre del
% paquete en otro repositorio).
SimTools.scripts.plot_data_table( ...
    mm(2023,12):mm(2024,4), ...         % Rango de fechas (columnas de la tabla)
    data_table, ...                     % Datos (una columna por serie)
    'Parent', table_p, ...              % Dibuja la tabla en el panel inferior
    'SeriesNames', {'SVAR50IPEI Abr 2024', 'SVAR50IPEI Abr 2024'},... % Nombre de cada fila
    'TextColor', text_Color, ...
    'ColNameWidth', 0.23, ...           % Ancho de la columna de nombres
    'FontSize', 11 ...
    );

%% 4. Graficar en los ejes del panel superior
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
