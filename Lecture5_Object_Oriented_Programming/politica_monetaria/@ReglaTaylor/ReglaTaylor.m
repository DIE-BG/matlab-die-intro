classdef ReglaTaylor
    %REGLATAYLOR  Clase de VALOR para una regla de Taylor.
    %
    %   i = rNeutral + pi + phiPi*(pi - meta) + phiY*brecha
    %
    %   regla = ReglaTaylor()                  % valores por defecto
    %   regla = ReglaTaylor(1.0, 4, 0.5, 0.5)  % rNeutral, meta, phiPi, phiY
    %   regla.evaluate(5.5)                    % tasa sugerida con pi = 5.5%
    %   regla.evaluate(serie)                  % tambien acepta SerieInflacion
    %
    %   Las propiedades son publicas a proposito, para mostrar que una
    %   clase de valor se COPIA:  r2 = regla; r2.meta = 3;  regla no cambia.
    %
    %   NOTA: parametros ILUSTRATIVOS, no son los del Banguat.

    properties
        rNeutral = 1.0;   % tasa real neutral, en %
        meta     = 4.0;   % meta de inflacion, en %
        phiPi    = 0.5;   % respuesta a la inflacion
        phiY     = 0.5;   % respuesta a la brecha del producto
    end

    methods
        function obj = ReglaTaylor(rNeutral, meta, phiPi, phiY)
            % Todos los argumentos son opcionales: tienen valor por defecto
            arguments
                rNeutral (1,1) double = 1.0
                meta     (1,1) double = 4.0
                phiPi    (1,1) double = 0.5
                phiY     (1,1) double = 0.5
            end
            obj.rNeutral = rNeutral;
            obj.meta     = meta;
            obj.phiPi    = phiPi;
            obj.phiY     = phiY;
        end
    end

    % Metodos en archivos separados (@ReglaTaylor/*.m)
    methods
        i = evaluate(obj, infl, brecha)
    end
end
