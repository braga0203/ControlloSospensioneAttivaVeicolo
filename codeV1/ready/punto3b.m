


%% PROGETTAZIONE del regolatore

addpath('C:\Users\braga\Documents\Matlab\Unibo\ControlliAutomatici\Autonomia_Esercitazioni\Controllo_sospensione_attiva_veicolo\codeV1\function');

% Variabile complessa
s=tf('s');

%% 1. Regolatore statico
mu_s_error = (DD_star+WW_star)/e_star;
mu_s_dist  = 10^(A_d/20);

% Guadagno statico (Modulo di Bode in pulsazione critica) dell'impianto
% ?
G_0 = abs(evalfr(GG,0));

% Modulo dell'impianto alla frequenza massima del disturbo
G_omega_d_MAX = abs(evalfr(GG,j*omega_d_MAX)); 

if scenario_errore_regime=='A'
    if(ingresso =='G')
        RR_s=1/s;
    elseif (ingresso == 'R')
        RR_s=1/s^2;
    elseif (ingresso == 'P')
        RR_s=1/s^3;
    end
else
    %guadagno regolatore statico
    RR_s = max(mu_s_error/G_0,mu_s_dist/G_omega_d_MAX); 
end

%% 2. Modello esteso: nuova rappresentazione del sistema 

% Sistema esteso
GG_e = RR_s*GG;

% aggiungere tolleranza 
