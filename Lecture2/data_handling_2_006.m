% Este script muestra como manejar fechas, crear timetables, importar CSV
% con fechas, sincronizar y filtrar.
%
% NOTA: los datos de inflacion son ILUSTRATIVOS (aproximados), en % interanual.

% Limpiar workspace y ventana de comandos
clear; clc;

%% Fechas en MATLAB
% Crear una serie de fechas: primer dia de cada mes de 2023
fechas = datetime(2023,1,1) + calmonths(0:11);
disp('Fechas generadas:');
disp(fechas);

% Dar formato a las fechas (CUIDADO: MM = mes, mm = minutos)
fechasTexto = string(fechas, 'yyyy-MM');
disp('Fechas con formato:');
disp(fechasTexto);

%%
% Explicacion de datetime en MATLAB
% datetime es el tipo de dato de MATLAB para fechas y horas. Permite crear
% arreglos de fechas, hacer aritmetica con ellas y darles formato.
%
% Funciones principales:
% - datetime                       : crear fechas
% - string(fechas, formato)        : convertir fechas a texto
% - year, month, quarter, day      : extraer componentes
% - caldays, calmonths, calyears   : aritmetica de calendario
%
% Ejemplo:
% fechas = datetime(2023,1,1) + calmonths(0:11);
% Crea 12 fechas: el primer dia de cada mes de 2023.

%% Crear un timetable
% Inflacion mensual de Guatemala en 2023
Fecha = fechas';
Guatemala = [9.4; 8.7; 8.7; 7.0; 6.0; 5.5; 4.6; 4.2; 3.9; 3.9; 4.0; 4.2];

tt = timetable(Fecha, Guatemala);

disp('Timetable creado:');
disp(tt);

%% Importar un CSV con fechas
% inflacion_paises.csv: inflacion mensual 2023-2024 de cuatro paises
csvFile = 'inflacion_paises.csv';

ttPaises = readtimetable(csvFile);
disp('Timetable importado:');
disp(ttPaises);

%% Sincronizar timetables
% Tasa lider de Guatemala con datos trimestrales (otras fechas)
FechaTasa = datetime(2023,[1 4 7 10],1)';
TasaLider = [4.50; 5.00; 5.00; 5.00];
ttTasa = timetable(FechaTasa, TasaLider);

% Sincronizar: junta ambas series por fecha (NaN donde falta el dato)
ttSync = synchronize(tt, ttTasa);
disp('Timetable sincronizado:');
disp(ttSync);

% Rellenar con el ultimo valor conocido
ttSync = synchronize(tt, ttTasa, 'union', 'previous');
disp('Timetable sincronizado (rellenando con el valor anterior):');
disp(ttSync);

%% Filtrar por fecha
% Seleccionar solo el primer semestre de 2024
mask = year(ttPaises.Fecha) == 2024 & month(ttPaises.Fecha) <= 6;
datos2024 = ttPaises(mask, :);
disp('Datos filtrados (enero-junio 2024):');
disp(datos2024);

%% Exportar el timetable filtrado
newCSVFile = 'inflacion_2024_S1.csv';
writetable(timetable2table(datos2024), newCSVFile);
disp(['Datos guardados en: ', newCSVFile]);
