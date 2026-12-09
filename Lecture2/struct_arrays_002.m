% MATLAB Script: Struct arrays
%
% Un struct array es un arreglo de structs que comparten los mismos campos.
% Idea para recordar: si un struct es una "ficha", un struct array es un
% "fichero" con muchas fichas iguales (una por pais).
%
% NOTA: los valores de este script son ILUSTRATIVOS (aproximados).

clear; clc;

%% 1. Crear un struct array
% Cada elemento paises(i) es la ficha de un pais.


paises(1).nombre       = 'Guatemala';
paises(1).inflacion    = 4.2;     % % interanual
paises(1).crecimiento  = 3.5;     % % real anual
paises(1).tasaPolitica = 5.00;    % %

paises(2).nombre       = 'Honduras';
paises(2).inflacion    = 5.2;
paises(2).crecimiento  = 3.6;
paises(2).tasaPolitica = 3.00;

paises(3).nombre       = 'Costa Rica';
paises(3).inflacion    = 0.5;
paises(3).crecimiento  = 5.1;
paises(3).tasaPolitica = 6.00;

paises(4).nombre       = 'Mexico';
paises(4).inflacion    = 4.7;
paises(4).crecimiento  = 3.2;
paises(4).tasaPolitica = 11.25;


disp(paises);          % muestra el tamano y los campos
disp(size(paises));    % 1 x 4

%% 2. Acceder a los datos
% Primero el elemento (parentesis) y luego el campo (punto).

disp(paises(1).nombre);       % Guatemala
disp(paises(3).inflacion);    % 0.5000

%% 3. Agregar un campo nuevo
% Al agregar un campo a un elemento, TODOS los elementos lo reciben
% (vacio [] hasta que se le asigne un valor).

paises(1).metaInflacion = 4;
disp(paises(2));              % metaInflacion = [] por ahora

paises(2).metaInflacion = 4;
paises(3).metaInflacion = 3;
paises(4).metaInflacion = 3;




%% 4. Recorrer el struct array con un bucle

for i = 1:numel(paises)
    desvio = paises(i).inflacion - paises(i).metaInflacion;
    fprintf('%-12s inflacion: %5.2f%%  meta: %.0f%%  desvio: %+5.2f p.p.\n', ...
        paises(i).nombre, paises(i).inflacion, paises(i).metaInflacion, desvio);
end

%% 5. Extraer un campo de todos los elementos
% paises.inflacion devuelve varios valores sueltos (una "lista separada
% por comas"). Con corchetes [] se juntan en un vector numerico.

inflaciones = [paises.inflacion];
fprintf('Inflacion promedio: %.2f%%\n', mean(inflaciones));

% nombres_jt = [paises.nombre]

% Para texto se usan llaves {} y se obtiene un cell array (ver cells_004.m)
nombres = {paises.nombre};
disp(nombres);

%% 6. Filtrar elementos
% Paises con inflacion por encima de su meta (indexacion logica).

mask = [paises.inflacion] > [paises.metaInflacion];
sobreMeta = paises(mask);
disp('Paises con inflacion sobre la meta:');
disp({sobreMeta.nombre});


% Tercera letra del tercer país
paises(3).nombre(3)

%% 7. Ordenar un struct array
% sort devuelve el orden (idx), que luego se usa para reordenar.

[~, idx] = sort([paises.inflacion], 'descend');
paisesOrdenados = paises(idx);

disp('Paises ordenados por inflacion (de mayor a menor):');
disp({paisesOrdenados.nombre});

%% 8. Adelanto: de struct array a tabla
% Las tablas (tables_003.m) muestran estos mismos datos de forma mas comoda.

disp(struct2table(paises));
