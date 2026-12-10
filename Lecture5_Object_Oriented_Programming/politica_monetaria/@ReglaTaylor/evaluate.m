function i = evaluate(obj, infl, brecha)
% EVALUATE  Tasa de interes sugerida por la regla de Taylor.
% infl puede ser un numero, un vector o un objeto SerieInflacion
% (polimorfismo: el mismo metodo acepta distintos tipos).
arguments
    obj
    infl                  % sin tipo: acepta numeros o SerieInflacion
    brecha double = 0     % brecha del producto, opcional
end
if isa(infl, 'SerieInflacion')
    infl = infl.valores;
end
i = obj.rNeutral + infl + obj.phiPi .* (infl - obj.meta) ...
    + obj.phiY .* brecha;
end
