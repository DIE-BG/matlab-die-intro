classdef SerieInflacion
    %SERIEINFLACION  Clase de VALOR para una serie de inflacion interanual,
    %con fechas de IRIS (mm, qq, yy).
    %
    %   Cada metodo esta en su propio archivo dentro de la carpeta
    %   @SerieInflacion. Este archivo solo tiene las propiedades, el
    %   constructor y las firmas de los metodos.
    %
    %   Requiere IRIS iniciado (irisstartup).
    %
    %   s = SerieInflacion("Guatemala", mm(2023,1):mm(2023,12), valores)
    %   gtm - mex,  gtm - 4                  % sobrecarga de -
    %   plot_it(series, [], 4, 1)            % grafica con banda de meta

    % Se pueden leer desde afuera (s.valores) pero NO modificar
    % (s.valores(1) = 0 da error). Asi fechas y valores siempre cuadran.
    % public, protected, privado
    properties (GetAccess = public, SetAccess = private)
        pais    = "";
        fechas            % fechas IRIS (DateWrapper), vector columna
        valores = zeros(0, 1);   % inflacion interanual, en %
    end



    methods
        function obj = SerieInflacion(pais, fechas, valores)
            % El constructor SIEMPRE va en el archivo del classdef.

            % Bloque arguments: todos tienen valor por defecto, asi
            % SerieInflacion() crea una serie vacia.
            % Validadores entre { }:
            %   mustBeNonzeroLengthText  de MATLAB: texto no vacio
            %                   (por eso el valor por defecto no es "")
            %   mustBeDateIRIS  propio (mustBeDateIRIS.m): fechas IRIS
            %   mustBeVector    de MATLAB: vector fila o columna, no matriz
            %   mustBeReal      de MATLAB: sin numeros complejos
            % (mustBeVector requiere MATLAB R2020b o posterior)
            arguments
                pais    (1,1) string {mustBeNonzeroLengthText} = "Sin nombre"
                fechas  {mustBeDateIRIS, mustBeVector} = DateWrapper.empty(0, 1)
                valores double {mustBeReal, mustBeVector} = zeros(0, 1)   % inflacion, en %
            end

            if numel(fechas) ~= numel(valores)
                error('SerieInflacion:tamanio', ...
                    'fechas y valores deben tener el mismo numero de datos.');
            end

            obj.pais    = pais;
            obj.fechas  = fechas(:);     % siempre vector columna
            obj.valores = valores(:);
        end
    end

    % Firmas de los metodos que estan en archivos separados.
    % Para metodos normales declararlas es opcional; sirve como indice.
    methods
        r  = minus(a, b)                  % sobrecarga del operador -
        ax = plot_it(s, ax, meta, tol)    % graficar
    end
end



