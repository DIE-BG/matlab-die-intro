function ax = plot_it(s, ax, meta, tol)
% PLOT_IT  Grafica una o varias series. Si se da la meta, dibuja la banda.
%   plot_it(s)                 nueva figura
%   plot_it(series, [], 4, 1)  nueva figura, con meta 4 +/- 1
%   plot_it(series, ax, 4, 1)  en ejes existentes
arguments
    s
    ax = []                   % ejes;
    meta double = []          % meta;
    tol (1,1) double = 1      % tolerancia de la banda
end
if isempty(ax)
    figure();
    ax = axes();
end
hold(ax, 'on');
for k = 1:numel(s)
    % Fechas IRIS -> datetime de MATLAB para usar plot normal
    plot(ax, DateWrapper.toDatetime(s(k).fechas), s(k).valores, ...
        'LineWidth', 1.5, 'DisplayName', s(k).pais);
end
if ~isempty(meta)
    yline(ax, meta,       'k--', 'HandleVisibility', 'off');
    yline(ax, meta + tol, 'k:',  'HandleVisibility', 'off');
    yline(ax, meta - tol, 'k:',  'HandleVisibility', 'off');
end
ylabel(ax, 'Inflacion interanual (%)');
legend(ax, 'show', 'Location', 'best');
grid(ax, 'on');
end
