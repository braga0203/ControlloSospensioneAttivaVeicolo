
%% Mappatura Specifiche 

%% 1. Precisione statica: Errore a regime 
scenario_errore_regime='B';

if scenario_errore_regime=='A'
    i=1; % TODO gestire errore nullo inserendo polo
else
    % Inversione della definizione di errore a regime 
    mu_s_error = (DD_star+WW_star)/e_star;
end

%% 2. Precisione dinamica: Sovraelongazione e tempo di assestamento

% Coefficiente minimo di smorzamento in funzione della sovraelongazione prescritta
xi_star = abs(log(S_star/100))/sqrt(pi^2 + log(S_star/100)^2);

% Margine di fase minimo 
Mf_min  = max(xi_star*100,Mf_star_esp);

% Spinta dalla bassa frequenza o specifica di assestamento 

omega_Ta_min = omega_plot_min;      % lower bound per il plot
omega_Ta_max = 172/(Mf_min*T_star); % ricontrollare !!

% Mappatura: Specifiche su tempo di assestamento
Bnd_Ta_x = [omega_Ta_min; omega_Ta_max; omega_Ta_max; omega_Ta_min];
Bnd_Ta_y = [0; 0; -150; -150];

% Intervallo di riferimento per la pulsazione critica
omega_c_min = omega_Ta_max;      
omega_c_max = omega_n_min;      

phi_up = Mf_min - 180;
phi_low = -270;                    % lower bound per il plot

% Mappatura: Specifiche su sovraelongazione e margine di fase
Bnd_Mf_x = [omega_c_min; omega_c_max; omega_c_max; omega_c_min];
Bnd_Mf_y = [phi_up; phi_up; phi_low; phi_low];

%% 3. Robustezza ai disturbi in uscita 

% Mappatura: Specifiche su attenuazione disturbi in uscita 
Bnd_d_x = [omega_d_min; omega_d_MAX; omega_d_MAX; omega_d_min];
Bnd_d_y = [A_d; A_d; -150; -150];

%% 4. Robustezza ai disturbi di misura

% Mappatura: Specifiche su attenuazione disturbi di misura
Bnd_n_x = [omega_n_min; omega_n_MAX; omega_n_MAX; omega_n_min];
Bnd_n_y = [-A_n; -A_n; 100; 100];

%% 5. Effetto mappatura specifiche: punto3a_extra;
