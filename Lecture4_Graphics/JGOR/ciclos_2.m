%{
Ciclos y gráficos
En ocasiones se cuenta con múltiples series que queremos graficar por lo
que se hace conveniente usar ciclos para hacerlo

Contenido:
  1. Crear 10 series y guardarlas en una estructura
  2. Graficarlas todas con un ciclo for
  3. Usar condicionales para resaltar una serie
  4. Un subplot por serie
%}

%% 1. Crear las series
% Dentro de los procesos que se tienen en la metodología de evaluación se
% hace uso de las estructuras para guardar distintos tipos de salidas y los
% ciclos facilitan la tarea al momento de graficar los resultados.

y = struct();                           % Estructura vacía para guardar las series
x = linspace(1,10);                     % 100 puntos entre 1 y 10
r = -1.5 + 3*rand(1,10);                % 10 factores aleatorios entre -1.5 y 1.5

for i = 1:10
   % y.(texto) es un "campo dinámico": el nombre del campo se arma como
   % texto en cada vuelta: 'y_1', 'y_2', ..., 'y_10'
   if i == 1
   y.(strcat('y_', num2str(i))) = log(x)';         % y_1 = ln(x), serie base

   else
   y.(strcat('y_', num2str(i))) = r(i)*log(x)';    % y_i = ln(x) escalado por r(i)
   end
   name_i{i} = strcat('y_', num2str(i));           % Guarda el nombre para la leyenda
end

%% 2. Graficar todas las series con un ciclo
% Inicializamos el gráfico
figure();

set(gcf, 'defaultaxesfontsize', 12, ...
    'Position', [350 120 1000 700]);

% Utilizamos el ciclo para graficar
for i = 1:10
   plot(y.(strcat('y_', num2str(i))));  % Grafica la serie i (eje X = índice)
   hold on                              % Conserva las series anteriores
end

% 'Interpreter','none' evita que el guion bajo se lea como subíndice
lgd = legend(name_i, 'Interpreter', 'none', 'Location', 'southoutside');
legend('boxoff')                        % Quita el recuadro de la leyenda
lgd.NumColumns = 5;                     % Reparte los 10 nombres en 5 columnas

%% 3. Resaltar la serie base con condicionales
% Podemos usar condicionales para darle una mejor vista al gráfico
figure();

set(gcf, 'defaultaxesfontsize', 12, ...
    'Position', [350 120 1000 700]);

for i = 1:10
   if i == 1
   % Serie base: línea gruesa con marcadores
   plot(y.(strcat('y_', num2str(i))), 'Linewidth', 2, 'marker', 'o',...
       'MarkerSize', 2);

   else
   % Resto de series: línea discontinua
   plot(y.(strcat('y_', num2str(i))), '--');
   end

   hold on
end

lgd = legend(name_i, 'Interpreter', 'none', 'Location', 'southoutside');
legend('boxoff')
lgd.NumColumns = 5;

%% 4. Un subplot por serie
% También podemos usar los ciclos con los subplots
figure();

set(gcf, 'defaultaxesfontsize', 12, ...
    'Position', [350 100 700 800]);     % Ventana más alta que ancha

for i = 1:10

subplot(5,2,i)                          % Cuadrícula 5x2; la posición i se llena por filas

plot(y.(strcat('y_', num2str(i))));

title(name_i{i}, 'Interpreter', 'none') % Título de cada subplot = nombre de la serie

end
