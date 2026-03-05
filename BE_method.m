function Z = BE_method(Z0, L, dt, nsteps, tol, maxit)
% BE_METHOD  Metodo di Eulero implicito per l'equazione del calore sul grafo
%
% Input:
%   Z0      : N x 3 coordinate iniziali
%   L       : Laplaciano del grafo
%   dt      : passo temporale
%   nsteps  : numero di passi
%   tol     : tolleranza solver
%   maxit   : iterazioni massime
%
% Output:
%   Z       : coordinate finali lisciate

    N = size(Z0,1);
    M = speye(N) + dt * L;

    Z = Z0;
    for j = 1:nsteps
        Z = MyMatrixSolver(M, Z, tol, maxit);
    end
end
