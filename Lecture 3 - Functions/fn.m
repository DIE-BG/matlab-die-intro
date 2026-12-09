%{
function [out1, out2, out3] = fn(x, y, z)
    tmp_x = x;
    tmp_y = y;
    
    out1 = x;
    out2 = string(y);
    out3 = {z};
end

% fn(1,2,3) -> 1 (solo devuelve solo el primer argumento de salida)
% [ans, ~, ~] = fn(1,2,3) % answer
% [a, ~, ~] = fn(1,2,3)

% [a, b] = fn(1,2,3) -> 1, "2" (solo devuelve los dos primeros argumentos de salida)
% [a, b, ~] = fn(1,2,3)

% [a, b, c] = fn(1,2,3) -> 1, "2", {3} (solo devuelve los tres primeros argumentos de salida)

% salidas tempranas
function out = fn(x)
    for i = 1:x
        if i <= 4
            disp(i + 1)
        else
            return
        end
    end
    out = x + 1;
end %return

%}

% Definir las entradas
% las salidas
% Salidas tempranas
% como definir valores por defecto
% verificar argumentos

% Regla 1. La primera función del archivo, es la principal.
% Regla 2. Todas las funciones definidas después de la primera función, son funciones auxiliares de la primera.
% Regla 2.1. Las funciones definidas dentro de la primera función, son auxiliares.
% Regla 3. Si uso una función dentro del bloque arguments, tiene que estar definida, fuera de la función con el bloque arguments.

% fn es la primera función del archivo, por lo que es la principal (Regla 1)
function out = fn(x, y, z, kwargs) 
    % x, y, z argumentos posicionales args (argins)
    % argumentos nombrados kwargs (vararings)
    arguments
        x (1, 1) {mustBeADoubleAndPositive} = 1.1
        y = 2
        z = 3
        kwargs.w1 = 4
        kwargs.w2 = 5
    end
    
    out = struct('x', aux_fn(x), 'y', y, 'z', z, 'kwargs_w1', kwargs.w1, 'kwargs_w2', kwargs.w2);
    
    assert(length(fieldnames(out)) == 5, "Unexpected number of fields in output");

% Esta función, es auxiliar de fn, y la definimos dentro de fn. (Regla 2.1)
function out2 = aux_fn(w)
    out2 = w + 1;
end

end


% Esta función, es auxiliar de fn, y se usa dentro del bloque arguments de fn, por lo que es también auxiliar. (Reglas 2 y 3)
function mustBeADoubleAndPositive(x)
    mustBeA(x, 'double');
    mustBePositive(x);
end

