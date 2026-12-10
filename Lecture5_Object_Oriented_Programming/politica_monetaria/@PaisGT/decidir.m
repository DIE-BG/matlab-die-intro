function obj = decidir(obj, infl)
% DECIDIR  Fija la nueva tasa lider dada la inflacion observada.
%   gua = gua.decidir(8.7)

% inflacion es una propiedad HEREDADA de Pais: se usa igual que las propias
obj.inflacion = infl;

% La tasa lider es la que sugiere la regla de Taylor
obj.tasa = obj.regla.evaluate(infl);
end
