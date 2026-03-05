function X = MyMatrixSolver(M, B, tol, maxit)
% MYMATRIXSOLVER  Metodo iterativo di Jacobi per MX = B
%
% Input:
%   M     : matrice sparsa (N x N)
%   B     : termine noto (N x 3)
%   tol   : tolleranza
%   maxit : massimo numero iterazioni
%
% Output:
%   X     : soluzione approssimata

N = size(M,1);
X = zeros(size(B));

% Diagonale di M come vettore
d = 1 ./ diag(M);  % sfrutta sparse
R = M - spdiags(diag(M),0,N,N);  % resto della matrice, sparso

for k = 1:maxit
    % aggiornamento Jacobi
    Xnew = (B - R*X) .* d;  % elemento per elemento
    if norm(Xnew - X,'fro') < tol
        X = Xnew;
        return;
    end
    X = Xnew;
end
end
