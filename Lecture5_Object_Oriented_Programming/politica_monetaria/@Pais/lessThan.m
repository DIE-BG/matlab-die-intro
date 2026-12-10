function tf = lessThan(p1, p2)
% LESSTHAN Sobrecarga del operador <  (p1 < p2 compara la inflacion).
% MATLAB busca un metodo llamado "lt" cuando se usa < con objetos Pais.
tf = [p1.inflacion] < [p2.inflacion];
end
