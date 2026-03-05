function A = build_adjacency(F, N)
% BUILD_ADJACENCY  Costruisce la matrice di adiacenza del grafo della mesh
%
% Input:
%   F : M x 3 matrice delle facce
%   N : numero di vertici
%
% Output:
%   A : N x N matrice di adiacenza sparsa

    A = sparse(N, N);

    for f = 1:size(F,1)
        i = F(f,1);
        j = F(f,2);
        k = F(f,3);

        A(i,j) = 1; A(j,i) = 1;
        A(j,k) = 1; A(k,j) = 1;
        A(k,i) = 1; A(i,k) = 1;
    end
end