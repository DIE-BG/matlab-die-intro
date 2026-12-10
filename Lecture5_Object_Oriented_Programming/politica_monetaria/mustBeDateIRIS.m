function mustBeDateIRIS(f)
% MUSTBEDATEIRIS  Funcion de validacion: da error si f no son fechas IRIS.
% Se usa en bloques arguments:  fechas {mustBeDateIRIS}
% Esta en su propio archivo, asi que cualquier clase o funcion la puede usar.
if ~isa(f, 'DateWrapper')
    error('SerieInflacion:fechas', ...
        'Las fechas deben ser fechas IRIS, por ejemplo mm(2024,1):mm(2024,12).');
end
end