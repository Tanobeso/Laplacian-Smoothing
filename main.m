clear; clc; close all;

%% === Caricamento mesh ===
[F,V] = read_off('noisybunny.off');
N = size(V,1);

%% === Costruzione grafo e Laplaciano ===
A = build_adjacency(F,N);
d = sum(A,2);
L = spdiags(d,0,N,N) - A;

%% === Parametri Eulero ===

if N < 5000
    % Mesh piccole Coniglio .005 .5 qualche spigolo 7? knot .004 .6
    dt = 0.005;            
    T  = 0.5;
    tol = 1e-12;
elseif N < 20000
    % Mesh medie Plank 0.002 1.2 buono  0.003 0.9 anche
    dt = 0.003;             
    T  = 0.9;
    tol = 1e-12;
else
    % Mesh grandi (altri esempi libreria)
    dt = 0.002;
    T  = 0.6;
    tol = 1e-12;
end

nsteps = round(T/dt);
maxit = 2000;

%% === Mesh originale ===
figure(1);
plot_mesh(F,V);
title('Mesh originale');
axis equal;
rotate3d on;

%% === Animazione ===
figure(2);
h = plot_mesh(F,V);
title('Laplacian smoothing');
axis equal;
rotate3d on;

Z = V;
plot_every = 5;

for j = 1:nsteps
    Z = BE_method(Z, L, dt, 1, tol, maxit);
    
    if mod(j, plot_every) == 0
        h.Vertices = Z;
        title(['Laplacian smoothing - step ', num2str(j)]);
        drawnow;
    end
end

%% === REPORT FINALE ===
fprintf('\n╔═════════════════════════════════════════════════════╗\n');
fprintf('║                    REPORT FINALE                    ║\n');
fprintf('╚═════════════════════════════════════════════════════╝\n\n');

fprintf('--- CONFIGURAZIONE ---\n');
fprintf('Numero vertici: %d\n', N);
fprintf('Numero facce: %d\n', size(F,1));
fprintf('Grado massimo grafo: %d\n', max(full(d)));
fprintf('Grado medio grafo: %.2f\n', mean(full(d)));
fprintf('\n');

fprintf('--- PARAMETRI NUMERICI ---\n');
fprintf('Passo temporale dt: %.4f\n', dt);
fprintf('Tempo totale T: %.2f\n', T);
fprintf('Numero di step: %d\n', nsteps);
fprintf('Tolleranza Jacobi: %.0e\n', tol);
fprintf('\n');

fprintf('--- METRICHE DI SMOOTHING ---\n');
smoothness_init = mean(sqrt(sum((L*V).^2,2)));
smoothness_final = mean(sqrt(sum((L*Z).^2,2)));
reduction_percent = 100 * (smoothness_init - smoothness_final) / smoothness_init;

fprintf('Smoothness iniziale: %.6f\n', smoothness_init);
fprintf('Smoothness finale:   %.6f\n', smoothness_final);
fprintf('Riduzione:           %.2f%%\n', reduction_percent);
fprintf('\n');

fprintf('--- CONSERVAZIONE DEL VOLUME ---\n');
minV_orig = min(V); maxV_orig = max(V);
minV_smooth = min(Z); maxV_smooth = max(Z);
volume_orig = prod(maxV_orig - minV_orig);
volume_smooth = prod(maxV_smooth - minV_smooth);
volume_loss = 100 * (volume_orig - volume_smooth) / volume_orig;

fprintf('Volume bounding box originale: %.4f\n', volume_orig);
fprintf('Volume bounding box smussato:  %.4f\n', volume_smooth);
fprintf('Perdita di volume:             %.2f%%\n', volume_loss);

if volume_loss > 50
    fprintf('ATTENZIONE: Perdita di volume >50%%\n');
elseif volume_loss > 40
    fprintf('Perdita di volume elevata, ma potenzialmente accettabile (Valutare visivamente)\n');
elseif volume_loss > 25
    fprintf('Perdita di volume moderata\n');
else
    fprintf('Buona conservazione del volume\n');
end
fprintf('\n');

fprintf('--- CONCLUSIONI ---\n');
if volume_loss < 25 && reduction_percent > 85
    fprintf('Smoothing buono con bassa perdità di volume\n');
elseif volume_loss < 40 && reduction_percent > 85
    fprintf('Smoothing buono con perdita volume accettabile\n');
elseif volume_loss > 50
    fprintf('Perdità volume elevata\n');
elseif reduction_percent < 70
    fprintf('Smoothing insufficiente\n');
else
    fprintf('Risultati accettabili\n');
end

fprintf('\n╔═══════════════════════════════════════════════════╗\n');
fprintf('║                    FINE REPORT                    ║\n');
fprintf('╚═══════════════════════════════════════════════════╝\n');