function die_anotaciones_EP(posicionX, posicionY, nota, varargin)
% die_anotaciones_EP coloca anotaciones con o sin flecha señalando los puntos.

p = inputParser;
    addParameter(p, 'Color', 'k');
    addParameter(p, 'FontSize', 10);
    addParameter(p, 'FontWeight', 'b');
    addParameter(p, 'Container', gcf);
    addParameter(p, 'IsAnt', false);
    addParameter(p, 'ShowArrow', true);
    addParameter(p, 'XAdjustment', 0);
    addParameter(p, 'YAdjustment', 0);
parse(p, varargin{:});
params = p.Results; 

x = get(gca, "XLim");
y = get(gca, "YLim");

posicionX = double(posicionX);
posicionY = double(posicionY);

if ~params.ShowArrow
    % Modo sin flecha: texto limpio en coordenadas de datos
    desplazamiento_y = 0.001 * (y(2) - y(1)); % 2.5% del alto del eje Y
    
    if params.IsAnt
        dy = -desplazamiento_y + params.YAdjustment;
        valign = 'top';    % Debajo del punto (serie anterior)
    else
        dy = desplazamiento_y + params.YAdjustment;
        valign = 'bottom'; % Encima del punto (serie actual)
    end
    
    for i = 1:length(nota)
        text(gca, ...
            posicionX(i) + params.XAdjustment, ...
            posicionY(i) + dy, ...
            nota(i), ...
            'Color', params.Color, ...
            'FontSize', params.FontSize, ...
            'FontWeight', params.FontWeight, ...
            'FontName', 'Arial', ...
            'HorizontalAlignment', 'center', ...
            'VerticalAlignment', valign ...
        );
    end
    return;
end

% Modo original con flecha (cuando ShowArrow = true)
axis_pos = get(gca, "Position");
note_x = axis_pos(1) + ((posicionX - x(1))/(x(2)-x(1))) * axis_pos(3);
note_y = axis_pos(2) + ((posicionY - y(1))/(y(2)-y(1))) * axis_pos(4);

for i = 1:length(nota)
    if params.IsAnt
        note = annotation(params.Container, ...
                "textarrow", ...
                [note_x(i) + 0.02, note_x(i)+params.XAdjustment], ...
                [note_y(i) - 0.02, note_y(i)+params.YAdjustment] ...
            );
    else
        note = annotation(params.Container, ...
                "textarrow", ...
                [note_x(i) + 0.02, note_x(i)+params.XAdjustment], ...
                [note_y(i) + 0.02, note_y(i)+params.YAdjustment] ...
            );
    end
    
    note.String = nota(i);
    note.Color = params.Color;
    note.FontSize = params.FontSize;
    note.FontWeight = params.FontWeight;
end
end