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

lessThan(cr,guate)                    % true: cr tiene menos inflacion
greaterThan(cr,guate)                 % false



%% 2. Arreglo de objetos Pais desde un CSV
% databank.fromCSV devuelve un databank: un struct con una Series por pais
db = databank.fromCSV('inflacion_paises.csv', 'CommentRow', {'.Comment'});

nombres_paises = fieldnames(db);      % Guatemala, Honduras, CostaRica, Mexico
metas = [4, 4, 3, 3];                 % metas ilustrativas, una por pais

% Un Pais por cada serie, con su ULTIMO dato de inflacion (2024M12)
paises = Pais.empty;
for k = 1:numel(nombres_paises)
    x = db.(nombres_paises{k});       % IRIS Series del pais
    paises(k) = Pais(nombres_paises{k}, x(x.End), metas(k));
end

disp(paises);                         % arreglo 1x4 de objetos Pais
disp([paises.inflacion])                    % juntar una propiedad de todos
disp(paises.desvio())
disp(paises.dentroDeMeta())                 % el metodo funciona con el arreglo
disp([paises(paises.dentroDeMeta()).nombre])   % quienes estan dentro de meta

%% 3. SerieInflacion: crear objetos desde el CSV
% Leer el CSV con IRIS: devuelve un databank (struct de Series)
% El CSV ya esta en formato IRIS: fila "Variables ->", fila ".Comment"
% y fechas 2023M01, igual que data_corr.csv de Lecture 2.
d = databank.fromCSV('inflacion_paises.csv', 'CommentRow', {'.Comment'});

% Una SerieInflacion por cada Series del databank
nombres = fieldnames(d);
series  = SerieInflacion.empty;
for k = 1:numel(nombres)
    x      = d.(nombres{k});         % IRIS Series de un pais
    fechas = x.Start : x.End;        % rango de fechas IRIS
    series(k) = SerieInflacion(nombres{k}, fechas, x(fechas));
end
disp(series)

gtm = series(1);                       % Guatemala
mex = series(4);                       % Mexico

gtm.valores                           % las propiedades se pueden leer
dat2str(gtm.fechas(1))                % fecha IRIS como texto: 2023M01

% Crear una serie a mano con un rango IRIS
manual = SerieInflacion("Zootopia", mm(2025,1):mm(2025,3), [4.1 3.9 3.8]);

%% 4. Sobrecarga de operadores: el metodo minus
brecha = gtm - mex;                    % diferencial de inflacion
desvio =  gtm- 4;                      % desvio respecto a la meta
brecha_serie = gtm - d.Mexico(d.Mexico.Start : d.Mexico.End);
gtm;                                   % gtm no cambio: clase de VALOR

%% 5. Encapsulamiento y validaciones
try
    gtm.valores(1) = 0;               % NO se permite: SetAccess = private
catch err
    disp(err.message)
end

% La forma correcta: crear una serie NUEVA con el constructor.
% Asi los datos vuelven a pasar por las validaciones de la clase.
nuevos = gtm.valores;                 % copia de los valores (leer si se puede)
nuevos(1) = 0;                        % se modifica la copia, no la serie
gtmCorregida = SerieInflacion(gtm.pais, gtm.fechas, nuevos);
gtmCorregida.valores(1)               % 0
gtm.valores(1)                        % 9.4: la serie original no cambio

try
    dif = gtm - manual;               % fechas distintas -> error controlado
catch err
    disp(err.message)
end

%% 6. Graficar
ax = series.plot_it([], 4, 1);        % todas las series con banda de meta
title(ax, 'Inflacion interanual');

%% 7. ReglaTaylor: clase de VALOR
regla = ReglaTaylor(1.0, 4, 0.5, 0.5);

regla.evaluate(4)                     % inflacion en meta -> 5%
regla.evaluate([3 4 5 6])             % vectorizado
regla.evaluate(gtm);                  % acepta una SerieInflacion

% Una clase de valor se COPIA al asignarla
r2 = regla;
r2.meta = 3;
regla.meta                            % sigue en 4: regla no cambio

%% 8. Herencia: PaisGT < Pais
% PaisGT ES UN Pais: hereda todo y agrega la tasa lider
gua = PaisGT(9.4, 5.0, regla);         % inflacion, tasa lider inicial, regla

isa(gua, 'Pais')                      % true: un hijo tambien es su padre
superclasses('PaisGT')                % de quien hereda

gua.nombre                            % propiedad heredada ("Guatemala")
gua.meta                              % propiedad heredada (4)
gua.tasa                              % propiedad nueva de PaisGT

gua.desvio()                          % metodo heredado de Pais, sin cambios
gua.dentroDeMeta()                    % metodo REDEFINIDO en PaisGT
lessThan(gua,cr)                      % metodo heredado: compara con un Pais

%% 9. PaisGT es clase de VALOR: hay que guardar el resultado
gua.decidir(3.75);                    % sin "gua = " el cambio se pierde
gua.tasa                              % sigue en 5

gua = gua.decidir(3.75);               % ahora si
gua.tasa                              % 4.625 = 1 + 3.75 + 0.5*(3.75 - 4)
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
