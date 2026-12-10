function tf = greaterThan(p1, p2)
% GREATERTHAN  true si p1 tiene MAS inflacion que p2.
%   greaterThan(guate, cr)
% Es un metodo normal: NO cambia el operador > (para eso deberia llamarse "gt").
tf = [p1.inflacion] > [p2.inflacion];
end
