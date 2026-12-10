function [obj, tasas] = simular(obj, serie)
% SIMULAR  Una decision por cada dato de una SerieInflacion.
%   [gua, tasas] = gua.simular(gtm)
%   tasas: vector con la tasa lider despues de cada decision
tasas = zeros(size(serie.valores));
for k = 1:numel(serie.valores)
    obj = obj.decidir(serie.valores(k));
    tasas(k) = obj.tasa;
end
end
