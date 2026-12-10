function tf = lessThan(p1, p2)
% LESSTHAN  true si p1 tiene MENOS inflacion que p2.
%   lessThan(cr, guate)
% Es un metodo normal: NO cambia el operador <. Para que cr < guate
% funcione, el metodo tendria que llamarse exactamente "lt".
tf = [p1.inflacion] < [p2.inflacion];
end
