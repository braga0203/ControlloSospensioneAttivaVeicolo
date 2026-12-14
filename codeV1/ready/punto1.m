
%% 1. Modello dinamico in forma di stato

% Equazione di stato ed equzione di uscita
f = @(x,u) [x(2); ...
    - gg ...        
    - (kk*x(1))/mm ...
    - (x(2)/mm) * ( bb + beta*(x(2)/v_0)^2 + beta*eta*(sin(eta*(x(2)/v_0)))^2 ) ...
    + (u/mm)];
h = @(x,u) x(1);

% Variabili simboliche di stato e ingresso
syms x1 x2 u real

x = [x1; x2];   % Vettore di stato
u1 = u;         % Variabile di ingresso

% Rappresentazione vettoriale simbolica delle funzioni f(x,u) e h(x,u)
f_sym = f(x,u);
h_sym = h(x,u);

%% 2. Coppia di equilibrio per il sistema

% Equazione di stato in funzione dello stato di equilibrio 
f_xe = @(u) f(x_e,u)'*[0;1];      

% Ingresso di equilibrio del sistema 
u_e = fzero(f_xe, 0);

%% 3. Linearizzazione del sistema dinamico

% Rappresentazione matriciale simbolica dei Jacobiani
A_sym = jacobian(f_sym, x);     % df/dx (matrice 2x2)
B_sym = jacobian(f_sym, u);     % df/du (matrice 2x1)
C_sym = jacobian(h_sym, x);     % dh/dx (matrice 1x2)
D_sym = jacobian(h_sym, u);     % dh/du (matrice 1x1)

% Rappresentazione tramite funzioni anonime dei Jacobiani
% 'Vars', {x, u} indica a MATLAB gli argomenti 
% Utile nel caso si volesse rendere simbolici i parametri
df_dx = matlabFunction(A_sym, 'Vars', {x, u});
df_du = matlabFunction(B_sym, 'Vars', {x, u});
dh_dx = matlabFunction(C_sym, 'Vars', {x, u});
dh_du = matlabFunction(D_sym, 'Vars', {x, u});

% Rappresentazine matriciale del Sistema Dinamico Linearizzato
A_lin = df_dx(x_e,u_e);
B_lin = df_du(x_e,u_e);
C_lin = dh_dx(x_e,u_e);
D_lin = dh_du(x_e,u_e);

% Modello Sistema Stato
modello = ss(A_lin,B_lin,C_lin,D_lin);
 
%% 4. Extra
punto1_extra;


