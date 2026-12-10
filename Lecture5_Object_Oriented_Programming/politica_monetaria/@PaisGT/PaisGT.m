classdef PaisGT < Pais
    %PAISGT  Guatemala: HEREDA de Pais y agrega la tasa lider.
    %
    %   "PaisGT < Pais" significa: un PaisGT ES UN Pais.
    %     - Hereda de Pais: nombre, inflacion, meta, tolerancia,
    %       desvio, lessThan (<), greaterThan (>)
    %     - REDEFINE: dentroDeMeta
    %     - AGREGA:   tasa, regla, decidir, simular
    %
    %   Como Pais es una clase de VALOR, PaisGT tambien lo es: hay que
    %   guardar el resultado de los metodos que cambian el objeto.
    %
    %   gua = PaisGT(9.4, 5.0, ReglaTaylor())   % inflacion, tasa, regla
    %   gua = gua.decidir(8.7)                  % nueva tasa lider
    %   [gua, tasas] = gua.simular(serie)       % una decision por mes

    % Propiedades NUEVAS (las de Pais ya vienen heredadas)
    properties (SetAccess = private)
        tasa  = 0;              % tasa de interes lider, en %
        regla = ReglaTaylor();  % un objeto dentro de otro (composicion)
    end

    methods
        function obj = PaisGT(inflacion, tasa, regla)
            % El constructor es lo unico que DEBE ir en este archivo.

            % Todos con valor por defecto: PaisGT() funciona sin argumentos.
            % (1,1) ReglaTaylor exige que regla sea un objeto ReglaTaylor.
            arguments
                inflacion (1,1) double      = 0
                tasa      (1,1) double      = 0
                regla     (1,1) ReglaTaylor = ReglaTaylor()
            end

            % 1. Llamar al constructor del PADRE: obj@Pais(...)
            obj@Pais("Guatemala", inflacion, 4);   % meta 4% +/- 1

            % 2. Lo propio de PaisGT
            obj.tasa  = tasa;
            obj.regla = regla;
        end
    end

    % Cada metodo esta en su propio archivo en @PaisGT/
    methods
        tf = dentroDeMeta(obj)              % REDEFINE el de Pais
        obj = decidir(obj, infl)           % NUEVO
        [obj, tasas] = simular(obj, serie) % NUEVO
    end
end
