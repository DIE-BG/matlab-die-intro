% MATLAB Tutorial: Using and Creating Tables
%
% Las tablas son una estructura de datos de MATLAB muy util para guardar
% datos heterogeneos: cada columna (variable) puede tener un tipo distinto.
%
% NOTA: los valores de este script son ILUSTRATIVOS (aproximados), pensados
% solo para practicar. No usarlos como cifras oficiales.

clear; clc;

%% 1. Crear una tabla a partir de arreglos
% Indicadores macroeconomicos anuales (en %) para varios paises.

Pais          = {'Guatemala'; 'Honduras'; 'Costa Rica'; 'Nicaragua'; ...
                 'Rep. Dominicana'; 'Mexico'};
Inflacion     = [4.2; 5.2; 0.5; 5.6; 4.8; 4.7];        % % interanual, dic
CrecimientoPIB = [3.5; 3.6; 5.1; 4.6; 2.4; 3.2];       % % real anual
TasaPolitica  = [5.00; 3.00; 6.00; 7.00; 7.00; 11.25]; % % fin de anio
DeudaPIB      = [27; 45; 61; 40; 59; 47];              % % del PIB

% Crear la tabla
T = table(Pais, Inflacion, CrecimientoPIB, TasaPolitica, DeudaPIB);

disp('Tabla creada a partir de arreglos:');
disp(T);

%% 2. Crear una tabla a partir de un struct array
% Cada elemento del struct array es una "ficha" de un pais; struct2table
% convierte cada ficha en una fila.

S(1).Pais = 'Guatemala';
S(1).Inflacion = 4.2;
S(1).CrecimientoPIB = 3.5;

S(2).Pais = 'Honduras';
S(2).Inflacion = 5.2;
S(2).CrecimientoPIB = 3.6;

S(3).Pais = 'Costa Rica';
S(3).Inflacion = 0.5;
S(3).CrecimientoPIB = 5.1;

T2 = struct2table(S);

disp('Tabla creada a partir de un struct array:');
disp(T2);

%% 3. Agregar una columna nueva
% Tasa de interes real ex post (aproximacion): tasa de politica - inflacion.

T.TasaReal = T.TasaPolitica - T.Inflacion;

disp('Tabla con la nueva columna TasaReal:');
disp(T);

%% 4. Documentar la tabla: unidades y descripciones
% Buena practica: dejar las unidades dentro de la propia tabla.

T.Properties.VariableUnits = {'', '%', '%', '%', '% PIB', 'p.p.'};
T.Properties.VariableDescriptions{'TasaReal'} = ...
    'Tasa de politica menos inflacion interanual';

summary(T);   % muestra tipo, unidades y estadisticos de cada columna

%% 5. Filtrar filas
% Paises con inflacion mayor a la meta de 4% (indexacion logica).

altaInflacion = T(T.Inflacion > 4, :);

disp('Paises con inflacion > 4%:');
disp(altaInflacion);

% Se pueden combinar condiciones con & y |
disp('Inflacion > 4% y tasa real positiva:');
disp(T(T.Inflacion > 4 & T.TasaReal > 0, :));

%% 6. Ordenar filas

disp('Tabla ordenada por inflacion (de mayor a menor):');
disp(sortrows(T, 'Inflacion', 'descend'));

%% 7. Formas de acceder a los datos
% Misma logica que en las cells: () devuelve una tabla, {} y . el contenido.

T.Inflacion           % vector (double)
T(:, 'Inflacion')     % tabla de una columna
T{:, 'Inflacion'}     % vector (double)
T{1, 'Pais'}          % cell con el nombre del primer pais

%% 8. Estadisticas por grupo
% Agregamos una columna de region y calculamos promedios por grupo.

T.Region = categorical({'CA'; 'CA'; 'CA'; 'CA'; 'Caribe'; 'Norteamerica'});

promedios = groupsummary(T, 'Region', 'mean', {'Inflacion', 'CrecimientoPIB'});

disp('Promedios por region:');
disp(promedios);

%% 9. Eliminar filas
% Eliminar paises con deuda mayor a 50% del PIB.

T(T.DeudaPIB > 50, :) = [];

disp('Tabla sin paises con deuda > 50% del PIB:');
disp(T);

%% 10. Crear una tabla sin definir variables antes
% Inflacion interanual de Guatemala por trimestre (ilustrativo).

T3 = table({'2023T1'; '2023T2'; '2023T3'; '2023T4'}, ...
           [8.7; 5.5; 3.9; 4.2], ...
           [5.00; 5.00; 5.00; 5.00], ...
           'VariableNames', {'Trimestre', 'Inflacion', 'TasaPolitica'});

disp('Tabla creada sin definir variables antes:');
disp(T3);

%% Equivalencia entre tablas de MATLAB y DataFrames de pandas (Python)
%
% 1. Crear:
%    - MATLAB: T = table(Pais, Inflacion, CrecimientoPIB);
%    - pandas: df = pd.DataFrame({'Pais': Pais, 'Inflacion': Inflacion,
%                                 'CrecimientoPIB': CrecimientoPIB})
%
% 2. Mostrar:
%    - MATLAB: disp(T)
%    - pandas: print(df)
%
% 3. Agregar una columna:
%    - MATLAB: T.TasaReal = T.TasaPolitica - T.Inflacion;
%    - pandas: df['TasaReal'] = df['TasaPolitica'] - df['Inflacion']
%
% 4. Filtrar filas:
%    - MATLAB: T(T.Inflacion > 4, :)
%    - pandas: df[df['Inflacion'] > 4]
%
% 5. Ordenar filas:
%    - MATLAB: sortrows(T, 'Inflacion', 'descend')
%    - pandas: df.sort_values(by='Inflacion', ascending=False)
%
% 6. Estadisticas por grupo:
%    - MATLAB: groupsummary(T, 'Region', 'mean', 'Inflacion')
%    - pandas: df.groupby('Region')['Inflacion'].mean()
%
% 7. Eliminar filas:
%    - MATLAB: T(T.DeudaPIB > 50, :) = [];
%    - pandas: df = df[df['DeudaPIB'] <= 50]
%
% 8. Resumen:
%    - MATLAB: summary(T)
%    - pandas: df.describe()
