
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Mostrare risposta al disturbo in uscita con ampiezza 10 e pulsazione omega_d_MAX %%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Funzione di sensitività
SS = 1/(1+LL);
figure(6);

% Simulazione disturbo in uscita a pulsazione 0.05
omega_d = 0.02;
tt = 0:1e-2:2*1e3;
DD = 2.5*1e-4;
dd = DD*(sin(1*omega_d*tt)+sin(2*omega_d*tt)+sin(3*omega_d*tt)+sin(4*omega_d*tt));
y_d = lsim(SS,dd,tt);

hold on, grid on, zoom on
plot(tt,dd,'m')
plot(tt,y_d,'b')
grid on
legend('d(t)','y_d(t)')
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Mostrare risposta al disturbo di misura con ampiezza 10 e pulsazione omega_n_min %%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Funzione di sensitività complementare
FF = LL/(1+LL);
figure(7);
% Simulazione disturbo di misura a pulsazione 1000
omega_n = 500;%=omega_n_min;
tt = 0:1e-5:2*1e-2;
NN = 5*1e-5;
nn = NN*(sin(1*omega_n*tt)+sin(2*omega_n*tt)+sin(3*omega_n*tt)+sin(4*omega_n*tt));
y_n = lsim(-FF,nn,tt);
hold on, grid on, zoom on
plot(tt,nn,'m')
plot(tt,y_n,'b')
grid on
legend('n(t)','y_n(t')