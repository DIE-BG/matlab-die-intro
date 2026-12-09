% MATLAB Script: Fechas y series de tiempo con IRIS
%
% Mismo contenido que data_handling_2_006.m, pero con IRIS Toolbox:
% 1. Fechas IRIS (mm, qq, yy) y rangos.
% 2. Crear una serie de tiempo (Series): tipo de cambio mensual SIMULADO.
% 3. Importar data_corr.csv como databank.
% 4. Transformar, filtrar, cambiar de frecuencia, combinar, graficar y exportar.
%
% Escrito para IRIS 20191112 (revisar si se usa otra version).

clear; clc;

%% 0. Iniciar IRIS
% Cambiar la ruta a donde este instalado IRIS en cada computadora.
% Solo hace falta la primera vez en cada sesion de MATLAB.

rutaIRIS = '/home/rubilin/Software/IRIS_20191112';

if isempty(which('irisversion'))
    addpath(rutaIRIS);
    irisstartup;
end

% MATLAB debe estar en la carpeta Lecture2 (verificar con pwd)
pwd

%% 1. Fechas en IRIS
% IRIS tiene su propio tipo de fecha: cada fecha "sabe" su frecuencia.
%   yy(anio)          -> anual
%   qq(anio, trim)    -> trimestral
%   mm(anio, mes)     -> mensual

fechaM = mm(2024, 1);          % enero 2024
fechaQ = qq(2001, 1);          % primer trimestre 2001

disp(dat2str(fechaM));         % '2024M01'
disp(dat2str(fechaQ));         % '2001Q1'

% Rangos: de una fecha a otra con :
rangoM = mm(2024, 1) : mm(2025, 12);      % 24 meses
fprintf('Numero de meses: %d\n', rnglen(rangoM));
disp(dat2str(rangoM(1:3)));

% Aritmetica: sumar n significa "n periodos despues"
disp(dat2str(fechaM + 3));     % '2024M04' (3 meses despues)
disp(dat2str(fechaQ + 4));     % '2002Q1'  (4 trimestres despues)

% Convertir a datetime de MATLAB (puente con data_handling_2_006.m)
disp(DateWrapper.toDatetime(rangoM(1:3)));

%% 2. Crear una serie de tiempo (Series)
% Una Series guarda datos + fechas + comentario en un solo objeto.
% Tipo de cambio mensual SIMULADO (no son datos reales).

rng(2026);
tc = Series(rangoM, 7.80 + cumsum(0.01 * randn(24, 1)), ...
    'Tipo de cambio Q/USD (simulado)');

disp(tc);

% Propiedades utiles
disp(dat2str(tc.Start));       % primera fecha
disp(dat2str(tc.End));         % ultima fecha
disp(comment(tc));             % comentario

%% 3. Importar data_corr.csv como databank
% data_corr.csv ya tiene formato IRIS: fila de nombres, filas de
% metadatos que empiezan con '.' y fechas tipo '2001Q1'.
% databank.fromCSV lo lee directamente: no hacen falta opciones de
% importacion ni convertir fechas a mano.
% Un databank es un struct: cada campo es una Series.

d = databank.fromCSV('data_corr.csv', 'CommentRow', {'.Comment'});

disp(fieldnames(d));           % ln_cpi_star, i_star
disp(d.i_star);
disp(comment(d.i_star));       % comentario leido de la fila .Comment

%% 4. Transformaciones
% ln_cpi_star esta en 100*log, asi que la diferencia ya es una variacion en %.
%   diff(x, -4) = x(t) - x(t-4)  -> variacion interanual
%   diff(x, -1) = x(t) - x(t-1)  -> variacion trimestral

d.infl_ia = diff(d.ln_cpi_star, -4);           % % a/a (aprox.)
d.infl_qa = 4 * diff(d.ln_cpi_star, -1);       % % trimestral anualizada
d.tasa_real = d.i_star - d.infl_ia;            % tasa real ex post (aprox.)

% Ponerles comentario para que la grafica y la exportacion queden documentadas
d.infl_ia   = comment(d.infl_ia,   'Inflacion PCE subyacente (% a/a)');
d.infl_qa   = comment(d.infl_qa,   'Inflacion PCE subyacente (% t/t anualizada)');
d.tasa_real = comment(d.tasa_real, 'Tasa real ex post (%)');

% Ultimos datos: con () se obtienen numeros, con {} una Series
ultimos = qq(2024, 1) : qq(2025, 4);
disp([d.infl_ia(ultimos), d.i_star(ultimos), d.tasa_real(ultimos)]);

%% 5. Filtrar por fechas
% Llaves {} devuelven una Series recortada; parentesis () devuelven numeros.

rangoReciente = qq(2020, 1) : qq(2025, 4);

reciente = d.infl_ia{rangoReciente};           % Series 2020Q1-2025Q4
disp(reciente);

valores2022 = d.infl_ia(qq(2022, 1) : qq(2022, 4));   % vector numerico
disp(valores2022);

% Recortar TODAS las series del databank a la vez
dReciente = databank.clip(d, qq(2020, 1), qq(2025, 4));
disp(dat2str(dReciente.i_star.Start));

%% 6. Cambiar de frecuencia y combinar
% El tipo de cambio es mensual y los datos de EE. UU. trimestrales.
% convert agrega de mensual a trimestral (promedio por defecto).

tcQ = convert(tc, 'Q', 'Method', @mean);       % promedio trimestral
tcQfin = convert(tc, 'Q', 'Method', 'last');   % dato de fin de trimestre

disp([tcQ, tcQfin]);

% Combinar series de la misma frecuencia en una sola (varias columnas)
combinado = [tcQ, d.infl_ia, d.i_star];
disp(combinado{tcQ.Range});                    % solo las fechas del tipo de cambio

% Llevar a frecuencia anual (promedio)
inflAnual = convert(d.infl_ia, 'Y');
disp(inflAnual{yy(2020) : yy(2025)});


%% 7. Exportar
% databank.toCSV guarda en el mismo formato IRIS que data_corr.csv.

databank.toCSV(d, 'eeuu_iris_desde_2020.csv', rangoReciente);
disp('Datos guardados en: eeuu_iris_desde_2020.csv');

% Puente con MATLAB puro: databank -> timetable
tt = databank.toTimetable(d, ["infl_ia", "i_star", "tasa_real"]);
disp(tail(tt));
