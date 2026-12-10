function tf = dentroDeMeta(obj)
% DENTRODEMETA  true si la inflacion esta dentro de meta +/- tolerancia.
% Un metodo puede llamar a otro metodo de la misma clase.
tf = abs(obj.desvio()) <= [obj.tolerancia];
end
