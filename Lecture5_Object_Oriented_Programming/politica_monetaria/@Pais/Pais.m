classdef Pais
    %PAIS  Primera clase: un pais con su inflacion y su meta de inflacion.

    %   Este archivo solo tiene propiedades, constructor y firmas.
    %
    %   guate = Pais("Guatemala", 4.2)      % meta 4% +/- 1 por defecto
    %   cr    = Pais("Costa Rica", 0.5, 3)  % meta de 3%
    %   lessThan(cr, guate)                 % compara inflacion
    %   guate.dentroDeMeta()                % true / false
    %
    %   NOTA: datos ILUSTRATIVOS.

    properties
        nombre     = "";
        inflacion  = 0;   % inflacion interanual, en %
        meta       = 4;   % meta de inflacion, en %
        tolerancia = 1;   % margen de tolerancia, +/- puntos porcentuales
    end

    methods
        function obj = Pais(nombre, inflacion, meta, tolerancia)
            % El constructor SIEMPRE va en el archivo del classdef.

            % Bloque arguments (MATLAB R2019b o posterior):
            %   nombre (tamano) tipo = valor por defecto
            % - Valida tamano y tipo de cada argumento (y convierte si
            %   puede: 'Guatemala' en char pasa a string).
            % - Si falta un argumento, usa el valor por defecto.
            % Todos tienen valor por defecto para que Pais() funcione sin
            % argumentos.

            arguments
                nombre    (1,1) string = ""
                inflacion (1,1) double = 0    % inflacion interanual, en %
                meta       (1,1) double = 4    % meta de inflacion, en %
                tolerancia (1,1) double = 1    % +/- puntos porcentuales
            end

            % asignamos los argumentos a las propiedades del objeto.
            obj.nombre     = nombre;
            obj.inflacion  = inflacion;
            obj.meta       = meta;
            obj.tolerancia = tolerancia;
        end
    end

    % Firmas de los metodos que estan en archivos separados (@Pais/*.m).
    % Para metodos normales declararlas es opcional; sirve como indice.
    methods
        d  = desvio(obj)
        tf = dentroDeMeta(obj)
        tf = lessThan(p1, p2)       % menos inflacion que p2
        tf = greaterThan(p1, p2)    % mas inflacion que p2
    end
end
