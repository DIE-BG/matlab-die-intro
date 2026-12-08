% MATLAB Script: Cell arrays
%
% Un cell array es un arreglo de "celdas", y cada celda puede guardar
% cualquier cosa: numeros, texto, vectores de distinto tamano, fechas,
% structs u otros cells.
% Idea para recordar: "cajas que guardan cualquier cosa".
%   ()  -> devuelve la CAJA (otro cell)
%   {}  -> devuelve lo que hay DENTRO de la caja
%
% NOTA: los valores de este script son ILUSTRATIVOS (aproximados).

clear; clc;

%% 1. Crear cell arrays

% Cell vacio de 3x2 (6 cajas vacias)
C1 = cell(3, 2);
disp(C1);

% Cell con valores: datos de distinto tipo y tamano
C2 = {'Guatemala',             4.2; ...
      [3.4 4.8 3.1 9.2 4.2],   datetime(2023, 12, 31)};
disp(C2);

%% 2. Acceder al CONTENIDO con llaves {}

pais        = C2{1, 1};   % 'Guatemala'      (char)
inflacion   = C2{1, 2};   % 4.2              (double)
historia    = C2{2, 1};   % vector 1x5       (double)
fechaCorte  = C2{2, 2};   % 31-Dec-2023      (datetime)

fprintf('%s: inflacion de %.1f%% al %s\n', pais, inflacion, string(fechaCorte));
fprintf('Inflacion maxima del periodo: %.1f%%\n', max(historia));

% Se puede indexar dentro del contenido: tercer dato del vector historico
disp(C2{2, 1}(3));

%% 3. Acceder a la CAJA con parentesis ()

caja = C2(1, 2);
disp(class(caja));        % 'cell'   -> es la caja
disp(class(C2{1, 2}));    % 'double' -> es el contenido

%% 4. El error mas comun: operar con la caja en lugar del contenido

resultado = C2{1, 2} + 1;      % funciona: 4.2 + 1
disp(resultado);

% Descomentar en clase para ver el error:
% resultado = C2(1, 2) + 1;    % ERROR: no se puede sumar un cell

%% 5. Uso tipico: series de distinta longitud
% Una matriz exige que todas las columnas tengan el mismo largo;
% un cell no.

nombresSeries = {'IPC mensual', 'PIB trimestral', 'Tasa lider'};
rng(1);
series = {100 + cumsum(rand(24, 1)), ...   % 24 observaciones
          3 + randn(8, 1), ...             % 8 observaciones
          [5.00; 5.00; 4.75; 4.50]};       % 4 observaciones

for k = 1:numel(series)
    fprintf('%-15s: %2d observaciones, promedio %.2f\n', ...
        nombresSeries{k}, numel(series{k}), mean(series{k}));
end

%% 6. cellfun: aplicar una funcion a cada celda

nObs      = cellfun(@numel, series);   % vector con el largo de cada serie
promedios = cellfun(@mean, series);
disp(table(nombresSeries', nObs', promedios', ...
    'VariableNames', {'Serie', 'Observaciones', 'Promedio'}));

%% 7. Modificar y agregar celdas

C2{1, 2} = 4.5;                          % cambiar un contenido
C2(3, :) = {'Fuente', 'BANGUAT'};        % agregar una fila de cajas
disp(C2);

%% Puntos importantes
% 1. Cada celda puede guardar un tipo de dato distinto.
% 2. {} para leer o modificar el CONTENIDO de una celda.
% 3. () para leer o modificar la CELDA misma (sigue siendo un cell).
% 4. Utiles para texto, listas de nombres y series de distinto largo.
%
% Errores comunes
% 1. Usar () cuando se quiere el contenido:
%       x = C2(1, 2);      % x es un cell, no el numero
% 2. Operar directamente con celdas:
%       C2(1, 2) + 1       % error
%       C2{1, 2} + 1       % correcto
% 3. Agregar filas con {} en lugar de ():
%       C2{4, :} = {'a', 'b'};   % error
%       C2(4, :) = {'a', 'b'};   % correcto
