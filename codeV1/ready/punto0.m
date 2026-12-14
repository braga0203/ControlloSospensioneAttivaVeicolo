%% Parametri del sistema
mm   = 250;             % [kg]      massa sostenuta dalla sospensione
bb   = 2000;            % [N s/m]   contributo viscoso di attrito     
beta = 350;             % [N s/m]   contributo viscoso di attrito  
eta  = 3;               %           contributo adimensionale viscoso
kk   = 14000;           % [N s/m]   costante elastica della molla
v_0  = 0.18;            % [m/s]     v_0 velocita di riferimento  
gg   = 9.81;            % [m/s^2]   accelerazione di gravita 

%% Stato di equilibrio del sistema
z_e = 0.14;             % [m]       Posizione di equilibrio sospensione
v_e = 0;                % [m/s]     Velocita di equilibrio sospensione

x_e = [z_e;v_e];    

%% Parametri grafico
omega_plot_min = 1e-4;  % [red/s] Margine inf w diagramma di Bode
omega_plot_max = 1e4;   % [red/s] Margine sup w diagramma di Bode

%% Errore a regime
e_star = 0.1;
e_null = 0;             % Scenario alternativo (extra progetto)

%% Caratteristiche segnali input
WW_star = 5*1e-3;       % Estermo superiore ampiezze segnali di ingresso      
DD_star = 5*1e-3;       % Estermo superiore ampiezze rumore in uscita

%% Specifiche prestazionali
S_star = 20;            % [20%]     Sovraelongazione massima
epsilon_star = 5;       % [5%]      Quota di assestamento
T_star = 0.28;          % tempo d'assestamento al 5%

% Margine di fase
Mf_star_esp = 60;

%% Attenuazione disturbo
A_d = 10;               % [dB] Attenuazione disturbo sull'uscita
A_n = 30;               % [dB] Attenuazione disturbo sulla misura

%% Bande di riferimento dei disturbi

% Banda di riferimento per rumore in uscita
omega_d_min = omega_plot_min;   % Approssimazione dello zero in scala log 
omega_d_MAX = 0.8;

% Banda di riferimento per rumore di misura
omega_n_min = 5*1e2;
omega_n_MAX = 2*1e3;

%% Segnali test funzionamento

% Gradino test di ingresso
WW = 5*1e-3;
t_star = 0;
y_ww = @(t) WW * double(t >= t_star);  % y_ww = @(t) WW * heaviside(t) 

% Sinusoide test di rumore in uscita
DD = 2.5*1e-4;
omega_dd = 0.2; 
k_dd = (1:4)';    
y_dd = @(t) DD * sum(sin(k * (omega_d * t)), 1);

% Sinusoide test di rumore di misura
NN = 5*1e-5;
omega_nn = 500; 
k_nn = (1:4)';    
y_nn = @(t) DD * sum(sin(k * (omega_d * t)), 1);

%% Parametri Analisi stabilità sistema

% Fattori additivi per le condizioni iniziali
bias_x1 = 0;
bias_x2 = 0;
bias_x  = [bias_x1,bias_x2];
bias_u  = 0;

%% Parametri Analisi robustezza sistema

% Fattori moltiplicativi per l'ampiezza dei segnali
weigths = [0.5 1 2 10 100 1000]; 