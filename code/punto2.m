
%solo per visualizzione, pulsazione minima e massima
omega_plot_min = 1e-4;
omega_plot_max = 1e4;

% Definizioni alternative con 
%   1.  GG = tf(modello)
%   2.  GG = C_lin*inv((s*eye(length(A_lin))-A_lin)*B_lin)+D_lin; 
%   3.  GG = C_lin*((s*eye(length(A_lin))-A_lin)\B_lin)+D_lin; 
%   4.  [num, den] = ss2tf(A_lin, B_lin, C_lin, D_lin);
%       GG = tf(num, den);


s = tf('s');
GG = C_lin*((s*eye(length(A_lin))-A_lin)\B_lin)+D_lin; 
figure(1)
bode(GG,{omega_plot_min,omega_plot_max});