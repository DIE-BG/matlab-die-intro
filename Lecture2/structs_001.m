% MATLAB Script: Introduccion a los structs
%
% Un struct agrupa datos relacionados bajo un mismo nombre. Cada dato se
% guarda en un "campo" con etiqueta, y cada campo puede ser de un tipo
% distinto (texto, numero, vector, fecha, otro struct...).
% Idea para recordar: un struct es una "ficha con etiquetas".
%
% NOTA: los valores de este script son ILUSTRATIVOS (aproximados).

clear; clc;

%% 1. Crear un struct
% Ficha con informacion basica de un pais.

gt = struct();
gt.nombre        = 'Guatemala';
gt.moneda        = 'Quetzal';
gt.metaInflacion = 4;                         % %
gt.anios         = 2019:2023;
gt.inflacion     = [3.4 4.8 3.1 9.2 4.2];     % % interanual a diciembre

disp('Struct gt:');
disp(gt);

hn = struct();
hn.nombre = 'Honduras';


%% 2. Acceder a los campos (notacion con punto)

fprintf('Pais: %s\n', gt.nombre);
fprintf('Moneda: %s\n', gt.moneda);
fprintf('Meta de inflacion: %.1f%%\n', gt.metaInflacion);

% Un campo se usa igual que cualquier variable
fprintf('Inflacion %d: %.1f%%\n', gt.anios(end), gt.inflacion(end));
fprintf('Inflacion promedio %d-%d: %.2f%%\n', ...
    gt.anios(1), gt.anios(end), mean(gt.inflacion));


% Indexacion logica con campos: anios con inflacion sobre la meta
mask = gt.inflacion > gt.metaInflacion;
aniosSobreMeta = gt.anios(mask);
disp('Anios con inflacion sobre la meta:');
disp(aniosSobreMeta);

%% 3. Structs anidados
% Un campo puede ser, a su vez, otro struct.

gt.politica.tasaLider = 5.00;
gt.politica.mes12= 3.5;               % %
gt.politica.ultimaDecision = 'Diciembre 2023';

gt.fuente.institucion = 'Banco de Guatemala';
gt.fuente.url = 'https://www.banguat.gob.gt';

fprintf('Tasa lider: %.2f%% (%s)\n', ...
    gt.politica.tasaLider, gt.politica.ultimaDecision);
fprintf('Fuente: %s\n', gt.fuente.institucion);

disp(gt);   % los structs anidados se muestran como [1x1 struct]

[m,i]= max(gt.inflacion);

gt.anios(i)

%% 4. Campos dinamicos: s.(nombre)
% El nombre del campo puede venir de una variable. Muy util para recorrer
% varias series con un bucle.

series = ["inflacion", "tipoCambio", "tasaLider"];
datos = struct();

rng(1);   % semilla para que los numeros aleatorios sean reproducibles
for k = 1:numel(series)
    nombre = series(k);
    datos.(nombre) = randn(12, 1);                      % 12 meses simulados
    datos.(nombre + "_prom") = mean(datos.(nombre));    % promedio
end

disp(datos)

disp('Struct creado con campos dinamicos:');
disp(datos);

% Leer un campo cuyo nombre esta guardado en una variable
campo = "tasaLider";
fprintf('Promedio de %s: %.3f\n', campo, datos.(campo + "_prom"));

% Lista de todos los campos del struct
disp(fieldnames(datos));

%% 5. Agregar y quitar campos

gt.notas = 'Datos ilustrativos';
fprintf('Tiene el campo notas? %d\n', isfield(gt, 'notas'));

gt = rmfield(gt, 'notas');
fprintf('Tiene el campo notas? %d\n', isfield(gt, 'notas'));
