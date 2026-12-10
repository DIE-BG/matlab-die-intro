function d = desvio(obj)
% DESVIO  Desvio de la inflacion respecto a la meta (puntos porcentuales).
% Los corchetes [obj.x] permiten usarlo con arreglos de paises.
d = [obj.inflacion] - [obj.meta];
end
