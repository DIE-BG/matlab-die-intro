% MATLAB Script: Importar y exportar datos con tablas
%
% 1. Leer un CSV "limpio" (indicadores_macro.csv, valores ILUSTRATIVOS).
% 2. Transformarlo y guardarlo en Excel y CSV.
% 3. Leer un archivo "sucio" con metadatos (data_corr.csv).

clear; clc;

%% 0. Rutas de los archivos
% Si solo se escribe 'archivo.csv', MATLAB lo busca en su carpeta actual
% (ver con pwd), que puede no ser la carpeta de este script. Por eso
% construimos la ruta completa a partir de la ubicacion del script.

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir)        % p. ej. si se ejecuta con F9 (Evaluate Selection)
    scriptDir = pwd;
end

archivoCSV = fullfile(scriptDir, 'indicadores_macro.csv');

%% 1. Leer un CSV en una tabla

T = readtable(archivoCSV);

disp('Datos leidos del CSV:');
disp(T);

%% 2. Transformar
% Tasa de interes real ex post (aprox.) = tasa de politica - inflacion

T.TasaReal = T.TasaPolitica - T.Inflacion;

%% 3. Exportar a Excel y a CSV
% writetable decide el formato por la extension del archivo.

archivoExcel = fullfile(scriptDir, 'indicadores_macro_modificado.xlsx');
writetable(T, archivoExcel, 'Sheet', 'Indicadores');
disp(['Datos guardados en: ', archivoExcel]);

archivoCSVnuevo = fullfile(scriptDir, 'indicadores_macro_modificado.csv');
writetable(T, archivoCSVnuevo);
disp(['Datos guardados en: ', archivoCSVnuevo]);

%% 4. Leer de nuevo el Excel (una hoja especifica)

T_excel = readtable(archivoExcel, 'Sheet', 'Indicadores');

disp('Datos leidos del Excel:');
disp(T_excel);

%% 5. Archivos "sucios": data_corr.csv
% Los archivos del trabajo rara vez vienen limpios. Este tiene 3 filas de
% metadatos antes de los datos y las fechas vienen como texto ('2001Q1').

archivoSucio = fullfile(scriptDir, 'data_corr.csv');

% Ver las primeras lineas del archivo tal como estan
lineas = readlines(archivoSucio);
disp(lineas(1:5));

% Si se lee sin opciones, MATLAB tiene que adivinar donde empiezan los
% datos y cuales son los nombres de las columnas:
intentoDirecto = readtable(archivoSucio);
disp(head(intentoDirecto));

% Mejor: decirle exactamente como leerlo con opciones de importacion
opts = delimitedTextImportOptions( ...
    'NumVariables',  3, ...
    'Delimiter',     ',', ...
    'DataLines',     [4 Inf], ...                         % datos desde la linea 4
    'VariableNames', {'Trimestre', 'ln_cpi_star', 'i_star'}, ...
    'VariableTypes', {'string', 'double', 'double'});

eeuu = readtable(archivoSucio, opts);

disp('Datos leidos con opciones de importacion:');
disp(head(eeuu));
disp(tail(eeuu));

% En data_handling_2_006.m convertimos la columna Trimestre en fechas y
% trabajamos estos datos como timetable.
