% TEST_INFLACION  Demostracion de programacion orientada a objetos con
% clases de inflacion y politica monetaria.
%
% Ejecutar seccion por seccion (Ctrl+Enter) desde la carpeta
% politica_monetaria.
%
% Cada clase esta en una carpeta @Clase, con un archivo por metodo:
%   @Pais, @PaisGT (hereda de Pais), @SerieInflacion, @ReglaTaylor
% Todas las fechas son fechas de IRIS (mm, qq, yy).
%
% NOTA: los datos y parametros son ILUSTRATIVOS.

clear; clc; close all;

%% 0. Iniciar IRIS
% Cambiar la ruta a donde este instalado IRIS en cada computadora.
rutaIRIS = '/home/rubilin/Software/IRIS_20191112';

if isempty(which('irisversion'))
    addpath(rutaIRIS);
    irisstartup;
end

% MATLAB debe estar en la carpeta politica_monetaria (verificar con pwd)
pwd

% Ver los archivos de una clase: cada metodo es un archivo
what('@SerieInflacion')
methods('SerieInflacion')

%% 1. Clase simple: Pais
% nombre, inflacion, meta , tolerancia
guate = Pais("Guatemala", 4.2);        % meta 4% por defecto
cr    = Pais("Costa Rica", 0.5, 3);    % meta 3%

guate.nombre                          % acceso con punto, como un struct
guate.desvio()                        % sintaxis objeto.metodo()
cr.desvio()
dentroDeMeta(cr)                      % sintaxis metodo(objeto): es lo mismo

lessThan(cr,guate);                   % sobrecarga de <  (metodo lt)
greaterThan(cr,guate);                % sobrecarga de >  (metodo gt)



%% 2. Arreglo de objetos Pais desde un CSV
T = readtable('indicadores_macro.csv', 'TextType', 'string');

paises = Pais.empty;
for k = 1:height(T)
    paises(k) = Pais(T.Pais(k), T.Inflacion(k));
end

paises                                % arreglo 1x6 de objetos Pais
[paises.inflacion]                    % juntar una propiedad de todos
paises.dentroDeMeta()                 % el metodo funciona con el arreglo
[paises(paises.dentroDeMeta()).nombre]   % quienes estan dentro de meta

%% 3. SerieInflacion: crear objetos desde el CSV
% Leer el CSV con IRIS: devuelve un databank (struct de Series)
d = databank.fromCSV('inflacion_paises.csv', ...
    'NameRow',          'Fecha', ...             % la fila de nombres empieza con "Fecha"
    'DateFormat',       'YYYY-MM-01', ...        % formato de fechas del CSV: 2023-01-01
    'EnforceFrequency', Frequency.MONTHLY);      % son datos mensuales

% Una SerieInflacion por cada Series del databank
nombres = fieldnames(d);
series  = SerieInflacion.empty;
for k = 1:numel(nombres)
    x      = d.(nombres{k});         % IRIS Series de un pais
    fechas = x.Start : x.End;        % rango de fechas IRIS
    series(k) = SerieInflacion(nombres{k}, fechas, x(fechas));
end
series

gtm = series(1)                       % Guatemala (llama a disp)
mex = series(4)                       % Mexico

gtm.valores                           % las propiedades se pueden leer
dat2str(gtm.fechas(1))                % fecha IRIS como texto: 2023M01

% Crear una serie a mano con un rango IRIS
manual = SerieInflacion("Ejemplo", mm(2025,1):mm(2025,3), [4.1 3.9 3.8])

%% 4. Sobrecarga de operadores: el metodo minus
brecha = gtm - mex                    % diferencial de inflacion
desvio = gtm - 4                      % desvio respecto a la meta
gtm                                   % gtm no cambio: clase de VALOR

%% 5. Encapsulamiento y validaciones
try
    gtm.valores(1) = 0;               % NO se permite: SetAccess = private
catch err
    disp(err.message)
end

try
    dif = gtm - manual;               % fechas distintas -> error controlado
catch err
    disp(err.message)
end

%% 6. Graficar
ax = series.plot_it([], 4, 1);        % todas las series con banda de meta
title(ax, 'Inflacion interanual');

%% 7. ReglaTaylor: clase de VALOR
regla = ReglaTaylor(1.0, 4, 0.5, 0.5)

regla.evaluate(4)                     % inflacion en meta -> 5%
regla.evaluate([3 4 5 6])             % vectorizado
regla.evaluate(gtm);                  % acepta una SerieInflacion

% Una clase de valor se COPIA al asignarla
r2 = regla;
r2.meta = 3;
regla.meta                            % sigue en 4: regla no cambio

%% 8. Herencia: PaisGT < Pais
% PaisGT ES UN Pais: hereda todo y agrega la tasa lider
gua = PaisGT(9.4, 5.0, regla)         % inflacion, tasa lider inicial, regla

isa(gua, 'Pais')                      % true: un hijo tambien es su padre
superclasses('PaisGT')                % de quien hereda

gua.nombre                            % propiedad heredada ("Guatemala")
gua.meta                              % propiedad heredada (4)
gua.tasa                              % propiedad nueva de PaisGT

gua.desvio()                          % metodo heredado de Pais, sin cambios
gua.dentroDeMeta()                    % metodo REDEFINIDO en PaisGT
cr.dentroDeMeta()                     % cr es Pais: usa la version del padre
gua > cr                              % operador heredado: compara con un Pais

%% 9. PaisGT es clase de VALOR: hay que guardar el resultado
gua.decidir(8.7);                     % sin "gua = " el cambio se pierde
gua.tasa                              % sigue en 5

gua = gua.decidir(8.7);               % ahora si
gua.tasa                              % 12.05 = 1 + 8.7 + 0.5*(8.7 - 4)
gua.inflacion                         % propiedad heredada, actualizada

%% 10. Simulacion con la serie de Guatemala y dos reglas distintas
agresiva = ReglaTaylor(1.0, 4, 1.5, 0.5);

guaBase = PaisGT(gtm.valores(1), 5.0, regla);
guaAgr  = PaisGT(gtm.valores(1), 5.0, agresiva);

[guaBase, tasasBase] = guaBase.simular(gtm);
[guaAgr,  tasasAgr]  = guaAgr.simular(gtm);

guaBase.dentroDeMeta();               % ultimo dato: diciembre 2024

t = DateWrapper.toDatetime(gtm.fechas);   % fechas IRIS -> datetime
figure();
plot(t, gtm.valores, '-o'); hold on;
stairs(t, tasasBase, 'LineWidth', 2);
stairs(t, tasasAgr,  'LineWidth', 2);
legend('Inflacion', 'Tasa lider (phiPi = 0.5)', 'Tasa lider (phiPi = 1.5)');
ylabel('%'); grid on;
