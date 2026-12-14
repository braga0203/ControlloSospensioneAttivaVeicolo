
%% 1. Rappresentazione frequenziale del sistema dinamico

% Funzione di trasferimento
[num, den] = ss2tf(A_lin, B_lin, C_lin, D_lin);
GG = tf(num, den);

% Poli e Zeri della funzione di trasferimento 
zz = zero(GG);
pp = pole(GG);

if isempty(zz) && length(pp)==2 ...
    && (real(pp(1))-real(pp(2)))<1e-10 ...
    && (imag(pp(1))+imag(pp(2)))<1e-10
    fprintf('Il sistema è del secondo ordine\n con poli complessi complementari\n');
else
    fprintf('Il sistema non è della forma desiderata\n');
    return;
end

%% 2. Analisi del sistema di secondo grado con poli cc

% Funzioni Matlab:
GG_0            = dcgain(GG);
[wn, zeta]      = damp(GG);
info_1          = stepinfo(GG, 'SettlingTimeThreshold', 1/100);
info_5          = stepinfo(GG, 'SettlingTimeThreshold', 5/100);
S_stepinfo      = info_5.Overshoot;
T_picco         = info_5.PeakTime;

% Pulsazione naturale 
w_n = abs(pp(1));

% Coefficiente di smorzamento
xi = abs(real(pp(1)))/abs(pp(1));

% Pulsazione di risonanza
w_r = w_n*(sqrt(1-2*xi^2));

% Guadagno 
K_guadagno = num(end)/den(end); 

% Picco di risonanza
GG_wr = abs(K_guadagno)/(2*abs(xi)*sqrt(1-xi^2));

% Approssimazione Tempo di assestamento al 1%
T_a_1 = 4.6/(xi*w_n);

% Approssimazione Tempo di assestamento al 5%
T_a_5 = 3/(xi*w_n);

% Tempo di picco
T_y_max = pi / (w_n*sqrt(1-xi^2));

% Sovraelongazione percentuale
S_percentuale = 100*exp((-pi*xi)/(sqrt(1-xi^2)));

%% 2. Stampa

fprintf('==============================================\n');
fprintf('=========[Funzione di trasferimento]==========\n');
fprintf('==============================================\n');
fprintf('Coefficienti numeratore:\n [%s]\n', sprintf(' %.4f', num));
fprintf('Coefficienti denominatore:\n [%s]\n', sprintf(' %.4f', den));
fprintf('Poli:\n %s\n', num2str(pp', '%.4f  '));
fprintf('Zeri:\n %s\n', num2str(zz', '%.4f  '));
fprintf('Guadagno:\t\t\t%s\n', num2str(K_guadagno));
fprintf('Pulsazione naturale:\t\t%s\n', num2str(w_n));
fprintf('Coefficiente di smorzamento:\t%s\n', num2str(xi));
fprintf('==============================================\n');
fprintf('===[Prestazioni in Risposta ad un gradino ]===\n');
fprintf('==============================================\n');
fprintf('Tempo di assestamento al 1%%:\t%.4f s\n', info_1.SettlingTime);
fprintf('Approssimazione:\t\t%.4f s\n', T_a_1);
fprintf('Tempo di assestamento al 5%%:\t%.4f s\n', info_5.SettlingTime);
fprintf('Approssimazione:\t\t%.4f s\n', T_a_5);
fprintf('Tempo di picco:\t\t\t%.4f s\n', T_y_max);
fprintf('Sovraelongazione percentuale:\t%.2f %%\n', S_percentuale);
fprintf('==============================================\n');

%% Grafici in punto2_extra;