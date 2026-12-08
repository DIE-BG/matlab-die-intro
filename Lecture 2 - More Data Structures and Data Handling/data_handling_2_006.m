% MATLAB Script: Fechas y timetables
%
% 1. Trabajar con fechas (datetime).
% 2. Crear un timetable (tipo de cambio mensual SIMULADO).
% 3. Importar datos trimestrales de EE. UU. (data_corr.csv).
% 4. Transformar, filtrar, cambiar de frecuencia, sincronizar y exportar.

clear; clc;

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir)        % p. ej. si se ejecuta con F9 (Evaluate Selection)
    scriptDir = pwd;
end

%% 1. Fechas en MATLAB
% Primer dia de cada mes, de enero 2024 a diciembre 2025 (24 meses).

fechas = datetime(2024, 1, 1) + calmonths(0:23);
disp(fechas(1:6));

% Formato para mostrar o exportar.
% CUIDADO: MM = mes, mm = minutos.
disp(string(fechas(1:3), 'yyyy-MM-dd'));   % correcto: 2024-01-01
disp(string(fechas(1:3), 'yyyy-mm-dd'));   % incorrecto: 2024-00-01 (minutos!)

% Cambiar el formato con el que se muestran
fechas.Format = 'MMM-yyyy';
disp(fechas(1:6));

% Extraer componentes
fprintf('Anio: %d, mes: %d, trimestre: %d\n', ...
    year(fechas(5)), month(fechas(5)), quarter(fechas(5)));

% Aritmetica con fechas
disp(fechas(1) + calmonths(3));           % tres meses despues
disp(between(fechas(1), fechas(end)));    % distancia en anios/meses/dias

% Resumen de funciones utiles:
% - datetime                       : crear fechas
% - year, month, quarter, day      : extraer componentes
% - days, calmonths, calquarters   : sumar o restar periodos
% - string(fechas, formato)        : convertir a texto
% (datestr, datenum y datevec son funciones antiguas; usar datetime)

%% 2. Crear un timetable
% Un timetable es una tabla cuyas filas estan indexadas por fechas.
% Tipo de cambio mensual SIMULADO (no son datos reales).

rng(2026);
Fecha = fechas';
TC = 7.80 + cumsum(0.01 * randn(24, 1));   % quetzales por dolar

tc = timetable(Fecha, TC);
disp(head(tc));

%% 3. Importar data_corr.csv como timetable
% El archivo tiene 3 filas de metadatos y fechas como texto ('2001Q1'),
% asi que lo leemos con opciones de importacion (ver data_handling_1_005.m).
% Variables:
%   ln_cpi_star : indice de inflacion subyacente PCE de EE. UU.
%                 (en 100*log, segun el formato del archivo)
%   i_star      : tasa efectiva de fondos federales (%)

archivo = fullfile(scriptDir, 'data_corr.csv');

opts = delimitedTextImportOptions( ...
    'NumVariables',  3, ...
    'Delimiter',     ',', ...
    'DataLines',     [4 Inf], ...
    'VariableNames', {'Trimestre', 'ln_cpi_star', 'i_star'}, ...
    'VariableTypes', {'string', 'double', 'double'});

datos = readtable(archivo, opts);

% Convertir '2001Q1' en una fecha: primer dia del trimestre
anio = str2double(extractBefore(datos.Trimestre, 'Q'));
trim = str2double(extractAfter(datos.Trimestre, 'Q'));
datos.Fecha = datetime(anio, 3*trim - 2, 1);
datos.Trimestre = [];

eeuu = table2timetable(datos, 'RowTimes', 'Fecha');
disp(head(eeuu));

%% 4. Transformaciones
% Inflacion interanual: diferencia del log contra 4 trimestres atras.

x = eeuu.ln_cpi_star;
eeuu.InflacionIA = [NaN(4, 1); x(5:end) - x(1:end-4)];   % % a/a (aprox.)

% Tasa real ex post (aprox.)
eeuu.TasaReal = eeuu.i_star - eeuu.InflacionIA;

disp(tail(eeuu));

%% 5. Filtrar por fechas

% Con timerange (forma recomendada)
reciente = eeuu(timerange(datetime(2020, 1, 1), datetime(2026, 1, 1)), :);
disp('Datos desde 2020:');
disp(reciente);

% Con condiciones sobre las fechas
datos2022 = eeuu(year(eeuu.Fecha) == 2022, :);
disp('Datos de 2022:');
disp(datos2022);

%% 6. Cambiar de frecuencia y sincronizar
% El tipo de cambio es mensual y los datos de EE. UU. trimestrales.
% retime lleva el tipo de cambio a trimestral (promedio) y synchronize
% une ambas series en las fechas comunes.

tcTrim = retime(tc, 'quarterly', 'mean');

combinado = synchronize(tcTrim, eeuu(:, {'InflacionIA', 'i_star'}), 'intersection');
disp('Tipo de cambio (trimestral) y datos de EE. UU.:');
disp(combinado);

%% 7. Grafica

figure;
plot(eeuu.Fecha, eeuu.InflacionIA, 'LineWidth', 1.5); hold on;
plot(eeuu.Fecha, eeuu.i_star, 'LineWidth', 1.5);
yline(2, '--', 'Meta 2%');
hold off; grid on;
legend('Inflacion PCE subyacente (% a/a)', 'Tasa de fondos federales (%)', ...
    'Location', 'best');
title('Estados Unidos: inflacion y tasa de politica');

%% 8. Exportar
% writetimetable guarda las fechas como primera columna.

archivoSalida = fullfile(scriptDir, 'eeuu_desde_2020.csv');
writetimetable(reciente, archivoSalida);
disp(['Datos guardados en: ', archivoSalida]);
