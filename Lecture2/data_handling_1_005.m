% MATLAB Script: Importar y exportar datos con tablas
%
% 1. Leer un CSV "limpio" (indicadores_macro.csv, valores ILUSTRATIVOS).
% 2. Transformarlo y guardarlo en Excel y CSV.
% 3. Leer un archivo "sucio" con metadatos (data_corr.csv).

clear; clc;

%% 0. Carpeta actual
% MATLAB busca los archivos en su carpeta actual. Antes de ejecutar,
% verificar con pwd que estamos en la carpeta Lecture2 (si no, usar cd).

pwd

archivoCSV = 'indicadores_macro.csv';

%% 1. Leer un CSV en una tabla

T = readtable(archivoCSV);

disp('Datos leidos del CSV:');
disp(T);

%% 2. Transformar
% Tasa de interes real ex post (aprox.) = tasa de politica - inflacion

T.TasaReal = T.TasaPolitica - T.Inflacion;

%% 3. Exportar a Excel y a CSV
% writetable decide el formato por la extension del archivo.

archivoExcel = 'indicadores_macro_modificado.xlsx';
writetable(T, archivoExcel, 'Sheet', 'Indicadores');
disp(['Datos guardados en: ', archivoExcel]);

archivoCSVnuevo = 'indicadores_macro_modificado.csv';
writetable(T, archivoCSVnuevo);
disp(['Datos guardados en: ', archivoCSVnuevo]);

%% 4. Leer de nuevo el Excel (una hoja especifica)

T_excel = readtable(archivoExcel, 'Sheet', 'Indicadores');

disp('Datos leidos del Excel:');
disp(T_excel);

%% 5. Archivos "sucios": data_corr.csv
% Los archivos del trabajo rara vez vienen limpios. Este tiene 3 filas de
% metadatos antes de los datos y las fechas vienen como texto ('2001Q1').

archivoReal = 'data_corr.csv';

% Ver las primeras lineas del archivo tal como esta
readtable('data_corr.csv')
lineas = readlines(archivoReal);
disp(lineas(1:5));

%addpath /home/rubilin/Software/IRIS_20191112
%irisstartup

data = databank.fromCSV(archivoReal);
