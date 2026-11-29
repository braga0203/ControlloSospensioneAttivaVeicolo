
%solo per visualizzione, pulsazione minima e massima
omega_plot_min = 1e-3;
omega_plot_max = 1e3;

% Calcolo con toolkit
% GG = tf(modello);
% bode(GG,{omega_plot_min,omega_plot_max});

s = tf('s');
GG = C_lin*((s*eye(length(A_lin))-A_lin)\B_lin)+D_lin; 
figure(1)
bode(GG,{omega_plot_min,omega_plot_max});