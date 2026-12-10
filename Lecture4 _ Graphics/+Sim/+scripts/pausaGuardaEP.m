function die_pausaGuardaEP(nombre_grafica, varargin)
% die_pausaGuarda guarda la gráfica luego de una pausa opcional para modificar.
%
% ## Syntax ##
%     die_pausaGuarda(nombre_grafica)
%     die_pausaGuarda(nombre_grafica, 'AutoSave', true)
%     die_pausaGuarda(nombre_grafica, 'Parent', handle)
%
% ## Inputs ##
% __nombre_grafica__ [char/string] - Ruta y nombre del archivo donde se guardará.
%
% ## Options ##
% 'AutoSave' [logical] - Si es true, no muestra el cuadro de pausa.
% 'Parent' [handle] - Objeto gráfico a guardar (por ejemplo, un uipanel o figura).
%
% ## Example ##
%     die_pausaGuarda('plots/figura1.png', 'Parent', main_p, 'AutoSave', true)

% -DIE
% -Modificado por ChatGPT - Agosto 2025

% --- Parseo de argumentos
p = inputParser;
    addParameter(p, 'AutoSave', false);
    addParameter(p, 'Parent', gcf);  % Por defecto guarda la figura completa
parse(p, varargin{:});
params = p.Results;

% --- Pausa para modificación manual
if ~params.AutoSave
    CreateStruct.Interpreter = 'tex';
    CreateStruct.WindowStyle = '';
    caja_mensaje = msgbox( ...
        {'\bf\fontname{Segoe UI}\fontsize{20}1. Modifique la gráfica'; ...
         '2. Presione OK'}, ...
        'Ayuda', ...
        'help', ...
        CreateStruct ...
    );
    caja_mensaje.Resize = 'on';
    uiwait(caja_mensaje);
end

% --- Guardado con exportgraphics
try
    exportgraphics(params.Parent, nombre_grafica, ...
        'BackgroundColor', 'white', ...  % Puedes cambiar a 'none' para fondo transparente
        'ContentType', 'image' ...
    );
    fprintf('Gráfico guardado en: %s\n', nombre_grafica);
catch ME
    warning('No se pudo guardar la gráfica: %s', ME.message);
end

close all;
end