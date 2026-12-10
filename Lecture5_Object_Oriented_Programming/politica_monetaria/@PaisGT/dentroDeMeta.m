function tf = dentroDeMeta(obj)
% DENTRODEMETA  REDEFINE el metodo de Pais.
% Primero usa la version del PADRE (sintaxis metodo@Padre) y despues
% agrega algo propio: un mensaje al estilo de un comunicado.
tf = dentroDeMeta@Pais(obj);

if tf
    estado = "DENTRO";
else
    estado = "FUERA";
end
fprintf('  %s: inflacion de %.1f%% %s de la meta de %.0f%% +/- %.0f pp\n', ...
        obj.nombre, obj.inflacion, estado, obj.meta, obj.tolerancia);
end
