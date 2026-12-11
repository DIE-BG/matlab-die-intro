%{
Como hacer un gráfico en Matlab

Veremos los tipos de gráficos más comúnes en el DIE comenzando por la
construcción de un gráfico simple que contenga algunas líneas, legenda,
título principal y en los ejes, entre otras adiciones.

Contenido:
  1. Ventana y ejes vacíos
  2. Primer gráfico (una línea con marcadores)
  3. Varias líneas, título y leyenda
  4. Combinar barras apiladas con una línea (gráfico de contribuciones)
  5. Subplots (varios gráficos en una misma ventana)
  6. Textos con fórmulas ('Interpreter', 'latex')
%}

%% 1. Ventana y ejes vacíos
% Comenzamos definiendo en espacio en el que vamos a gráficar
figure();                               % Abre una ventana (figura) nueva

set(gcf,...                             % gcf = "get current figure": la figura activa
    'defaultaxesfontsize', 12, ...      % Tamaño de letra por defecto de los ejes
    'Position', [350 120 1200 700]);    % [izquierda abajo ancho alto] en píxeles

ax = axes();                            % Crea unos ejes vacíos dentro de la figura


%% 2. Primer gráfico
% Ahora haremos nuestro primer gráfico
figure();

set(gcf,...
    'defaultaxesfontsize', 12, ...
    'Position', [350 120 1200 700]);

ax = axes();

x = linspace(1,10);                     % 100 puntos equiespaciados entre 1 y 10

% plot(x, y, 'Propiedad', valor, ...): las propiedades van en pares nombre-valor
plot(x, sin(x), 'Linewidth', 1.5, ...   % Grosor de la línea
    'marker', 'o', 'Markersize', 5,...  % Marcador circular de tamaño 5
    'Color', 'b', ...                   % Color de la línea: azul
    'MarkerFaceColor', [0.969 0.816 0.125],... % Relleno del marcador en RGB (0 a 1): amarillo
    'MarkerEdgeColor', 'none');         % Sin borde en los marcadores

%% 3. Varias líneas, título y leyenda
% El siguiente paso es añadir otras lineas al gráfico
figure();

set(gcf,...
    'defaultaxesfontsize', 12, ...
    'Position', [350 120 1200 700]);

ax = axes();

plot(x, sin(x), 'Linewidth', 1.5, 'marker', 'o', 'Markersize', 5,...
    'Color', 'b', 'MarkerFaceColor', [0.969 0.816 0.125],...
    'MarkerEdgeColor', 'none');

hold on                                 % Conserva lo graficado: lo siguiente se suma

plot(x, cos(x), 'Color', 'r', 'Linewidth', 1.5);  % Coseno en rojo
plot(x, log(x), '--g', 'Linewidth', 1.5);         % '--g' = línea discontinua verde

hold off                                % El próximo plot volverá a reemplazar

% Un cell array {...} en el título lo escribe en varios renglones
title({'Múltiples gráficos', 'enero 2025'});

% Un nombre por línea, en el mismo orden en que se graficaron
legend({'Seno', 'Coseno', 'ln'}, 'Location', 'northwest');

%% 4. Combinar gráficos: barras apiladas + línea
% Combinar graficos
% Es posible combinar tipos de gráficos
r = rand(1,100);                        % 100 números aleatorios entre 0 y 1
y = sin(x)-r;                           % Primera componente
b = [y; r]';                            % Matriz 100x2: cada columna es una componente
                                        % (y + r = sin(x), el "total")

% El siguiente paso es añadir otras lineas al gráfico
figure();

set(gcf,...
    'defaultaxesfontsize', 12, ...
    'Position', [350 120 1200 700]);

ax = axes();

bar(b, 'stacked');                      % Barras apiladas: una por fila, columnas apiladas

hold on
% Truco visual: una línea negra gruesa y encima una blanca más delgada
% da el efecto de línea blanca con contorno negro.
% Nota: se grafica contra el índice (1 a 100), igual que bar, para que
% la línea coincida con las barras.
plot(sin(x), 'Color', 'k', 'Linewidth', 6);
plot(sin(x), 'Color', 'w', 'Linewidth', 3);

ylim([-2, 1.3]);                        % Límites del eje Y

hold off

% La leyenda solo nombra las dos primeras series (las barras)
legend({'Azul', 'Naranja'}, 'Location', 'Best');  % 'Best' = donde estorbe menos

title({'Contribuciones', 'Febrero 25'});

%% 5. Subplots
% Subplots
figure();

set(gcf,...
    'defaultaxesfontsize', 12, ...
    'Position', [350 120 1000 700]);

% subplot(filas, columnas, posición): divide la figura en una cuadrícula
% y activa los ejes de la posición indicada
subplot(2,1,1);                         % 2 filas x 1 columna, posición 1 (arriba)
plot(x, sin(x), 'Linewidth', 1.5, 'marker', 'o', 'Markersize', 3,...
    'Color', 'b', 'MarkerFaceColor', [0.969 0.816 0.125],...
    'MarkerEdgeColor', 'none');

title({'Función seno', 'Febrero 25'});  % Afecta solo a los ejes activos

subplot(2,1,2);                         % Posición 2 (abajo)
bar(b, 'stacked');

hold on
plot(sin(x), 'Color', 'k', 'Linewidth', 6);
plot(sin(x), 'Color', 'w', 'Linewidth', 3);

ylim([-2, 1.3]);

hold off

legend({'Azul', 'Naranja'}, 'Location', 'Best');

title({'Contribuciones', 'Febrero 25'});

%% 6. Textos con fórmulas: 'Interpreter', 'latex'
% Por defecto MATLAB usa 'tex', que solo entiende _ ^ y letras griegas.
% Con 'latex' se pueden escribir fórmulas completas (fracciones, raíces,
% sumatorias). El texto matemático va entre signos de dólar: $...$
%
% Cuidado con 'latex':
%  - Las tildes no se muestran bien: escribir \'{o} en lugar de ó.
%  - Caracteres como % o _ fuera de $...$ dan error: escribir \% o \_.
figure();

set(gcf,...
    'defaultaxesfontsize', 12, ...
    'Position', [350 120 1200 700]);

ax = axes();

plot(x, sin(x), 'Linewidth', 1.5, 'Color', 'b');
hold on
plot(x, exp(-x/5).*sin(x), '--r', 'Linewidth', 1.5);  % Seno amortiguado
hold off

ylim([-1.2, 1.2]);

% Título con fórmula y una tilde escrita al estilo LaTeX
title('Funci\''{o}n amortiguada: $y = e^{-x/5}\sin(x)$', ...
    'Interpreter', 'latex');

% Etiquetas de los ejes
xlabel('$x$', 'Interpreter', 'latex');
ylabel('$f(x)$', 'Interpreter', 'latex');

% Leyenda: el argumento también funciona aquí
legend({'$\sin(x)$', '$e^{-x/5}\sin(x)$'}, ...
    'Interpreter', 'latex', 'Location', 'northeast');

% Texto dentro de la gráfica: text(x, y, texto) usa coordenadas de los datos.
% Ejemplo con la fórmula de la inflación interanual.
text(4.5, 0.9, ...
    '$\pi_t = \frac{P_t - P_{t-12}}{P_{t-12}} \times 100$', ...
    'Interpreter', 'latex', 'FontSize', 16);

% Los números de los ejes también pueden usar LaTeX
set(gca, 'TickLabelInterpreter', 'latex');
