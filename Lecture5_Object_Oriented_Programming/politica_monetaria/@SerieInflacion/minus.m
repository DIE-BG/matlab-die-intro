function r = minus(a, b)
% MINUS  Sobrecarga del operador -
%   gtm - mex   diferencial de inflacion (serie - serie)
%   gtm - 4     desvio respecto a la meta  (serie - numero)
% MATLAB llama a este metodo cuando usa - con un objeto SerieInflacion.
if isa(b, 'SerieInflacion')
    if ~isequal(double(a.fechas), double(b.fechas))
        error('SerieInflacion:fechas', ...
            'Las dos series deben tener las mismas fechas.');
    end
    r = SerieInflacion(a.pais + " - " + b.pais, a.fechas, a.valores - b.valores);
else
    r = SerieInflacion(a.pais, a.fechas, a.valores - b);
end
end
