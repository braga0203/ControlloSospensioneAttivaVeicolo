

clear all; close all; clc

%% Parametri
mm   = 250;     % [kg]      massa sostenuta dalla sospensione
bb   = 2000;    % [N s/m]   contributo viscoso di attrito     
beta = 350;     % [N s/m]   contributo viscoso di attrito  
eta  = 3;       %           contributo adimensionale viscoso
kk   = 14000;   % [N s/m]   costante elastica della molla
v_0  = 0.18;    % [m/s]     v_0 velocita di riferimento  
gg   = 9.81;    % [m/s^2]   accelerazione di gravita          



%% Modello dinamico in forma di stato
f = @(x,u) [x(2);-gg-(kk*x(1))/mm-(bb+beta*(x(2)/v_0)^2+beta*eta*(sin(eta*(x(2)/v_0)))^2)*(x(2)/mm)+(u/mm)];
h = @(x,u) x(1);


%% Calcolo coppia di equilibrio
z_e = 0.14;   % [m]       Posizione di equilibrio sospensione
v_e = 0;

x_e  = [z_e;v_e];

%u_e ingresso che annulla f_2 quando x(1) = z_e e x(2)=v_e = 0
%v_e = 0 annulla tutto il faattore viscoso
u_e  =  mm*gg+kk*z_e;       %-(mm)*(-gg-(kk*x(z_e))/mm);

% Verifica dell'equilibrio dinamico
f_e = f(x_e, u_e);
assert(norm(f_e) < 1e-10, 'Il punto di equilibrio non è verificato.');

fprintf('==============================================\n');
fprintf('Coppia di equilibrio del sistema:\n');
fprintf('  x_e = [z_e; v_e] = [%.2f m; %.2f m/s]\n', x_e(1), x_e(2));
fprintf('  u_e              = %.4f N\n', u_e);
fprintf('==============================================\n');
fprintf('Verifica equilibrio del sistema:\n');
fprintf('  f_e = [v_e; a_e] = [%.2f m/s; %.2f m/s^2]\n', f_e(1),f_e(2));
fprintf('==============================================\n');

%% Linearizzazione del sistema

% Jacobiano -> Risolvo per coppia di equilibrio (solo in questo caso evedinti semplificazioni)
% Evidenti semplificazione caso particolare consegna
%   Jacob_f_x = @(x, u) [
%       0, 1;
%       -kk/mm, ...
%       - (1/mm)    * ( bb + beta*(x(2)/v_0)^2 + beta*eta*(sin(eta*(x(2)/v_0)))^2)/mm ...
%       - (x(2)/mm) * ( (2*beta*x(2))/(v_0^2) + (beta*eta^2/v_0)*sin(2*eta*x(2)/v_0) ) 
%   ];
%  si usa 2sin(x)cos(x) = sin(2x)
%


% derivata prima di f rispetto a x -> A
Jacob_f_x = @(x,u)[...
    0,1;...
    -(kk/mm),...
    (1/mm) * (- ( bb + beta*(x(2)/v_0)^2 + beta*eta*(sin(eta*(x(2)/v_0)))^2))+...
    (x(2)/mm) * (- ( bb + (2*x(2)^2*beta)/(v_0^2) + beta*eta*(2*sin(eta*(x(2)/v_0)))*cos(eta*(x(2)/v_0)))*(eta/v_0) )
];
% derivata prima di f rispetto a u -> B
Jacob_f_u = @(x,u)[0;1/mm];
% derivata prima di h rispetto a x -> C
Jacob_h_u  = @(x,u)0;
% derivata prima di f rispetto a x -> D
Jacob_h_x  = @(x,u)[1,0];

% Sistema linearizzato
A_lin = Jacob_f_x(x_e,u_e);
B_lin = Jacob_f_u(x_e,u_e);
C_lin = Jacob_h_x(x_e,u_e);
D_lin = Jacob_h_u(x_e,u_e);
% Modello sistema stato
modello = ss(A_lin,B_lin,C_lin,D_lin);


