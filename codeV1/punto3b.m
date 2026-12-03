


%% PROGETTAZIONE del regolatori

addpath('function');

% Variabile complessa
s=tf('s');

%% 1. Regolatore statico
mu_s_error = (DD_star+WW_star)/e_star;
mu_s_dist  = 10^(A_d/20);

% Guadagno statico (Modulo di Bode in pulsazione critica) dell'impianto
G_0 = abs(evalfr(GG,0));

% Modulo dell'impianto alla frequenza massima del disturbo
G_omega_d_MAX = abs(evalfr(GG,j*omega_d_MAX)); 

if scenario_errore_regime=='A'
    k = mu_s_dist/G_omega_d_MAX;
    if(ingresso =='G')
        RR_s=k/s;
    elseif (ingresso == 'R')
        RR_s=k/s^2;
    elseif (ingresso == 'P')
        RR_s=k/s^3;
    end
else
    %guadagno regolatore statico
    RR_s = max(mu_s_error/G_0,mu_s_dist/G_omega_d_MAX); 
end

%% 2. Modello esteso: nuova rappresentazione del sistema 

% Sistema esteso
GG_e = RR_s*GG;

% Grafico sistema esteso
figure(4);
hold on;

% specifica rumore uscita
patch(Bnd_d_x, Bnd_d_y,'r','FaceAlpha',0.2,'EdgeAlpha',0); 

% specifica rumore misura
patch(Bnd_n_x, Bnd_n_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);

% specifica tempo di assestamento e sovraelongazione
patch(Bnd_Ta_x, Bnd_Ta_y,'b','FaceAlpha',0.2,'EdgeAlpha',0);

% Diagramma con margini
margin(GG_e,{omega_plot_min,omega_plot_max});

% specifica margine di fase
patch(Bnd_Mf_x, Bnd_Mf_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);
grid on, zoom on;

%% 6. Regolatore dinamico

scenario='D';

fprintf('==========================================================\n');
fprintf('========================[ Scentario %c ]===================\n',scenario);
fprintf('==========================================================\n');

if(scenario=='A')% Scenario A : una rete ritardante

    % Scelta arbitraria
    % 1. Pulsazione di taglio nel range ammissibile [w_c_min,w_c_max]
    omega_c_star = omega_c_min-2; %non ammissibile
    % 2. Margine di fase nel range ammissibile: [Mf_star > Mf_min]
    Mf_star = Mf_min + 5; 

    fprintf('==========================================================\n');
    fprintf('============[ Scelta arbitraria ]=========================\n');
    fprintf('==========================================================\n');
    fprintf('Frequenza di taglio scelta omega_c: %f\n',omega_c_star);
    fprintf('Intervallo di frequenze di taglio ammissibili: [%f,%f]\n',omega_c_min,omega_c_max);
    fprintf('Margine di fase scelto Mf_star: %f\n',Mf_star);
    fprintf('Margine di fase minimo Mf_min: %f\n',Mf_min);
    fprintf('==========================================================\n');

    % 3. Calcolo amplicazione richiesta dalla rete anticipatrice
    mag_omega_c_star = abs(evalfr(GG_e,j*omega_c_star)); % |G(j*omega_c_star)|
    M_star = 1/mag_omega_c_star ;% 10^(-mag_omega_c_star_db/20);

    % 4. Calcolo anticipo che la rete fornisce per raggiungere il margine di
    arg_omega_c_star = rad2deg(angle(evalfr(GG_e,j*omega_c_star))); % arg(G(j*omega_c_star))
    phi_star = Mf_star - 180 - arg_omega_c_star;

    % 5. Verifico condizioni di ammissibilità e restituisco funzioni di trasferimento
    tf_rete = rete_ritardatrice(omega_c_star,M_star,phi_star);

    % Il polo ad alta frequenza R_high_frequency lo scelgo con una duplice consegna
    %       1. Filtrare il rumore di misura ad alta frequenza, 
    %           evitando che venga amplificato dall'azione derivativa della rete di anticipo
    %           e inviato agli attuatori.
    %       2. Rendere il regolatore strettamente proprio 
    %           (numero di poli > numero di zeri), garantendone la realizzabilità fisica
    %           e un'adeguata attenuazione alle frequenze molto elevate.

    R_high_frequency = 1/(1 + s/4e3);
    fprintf('R_high_frequency: %f\n',1/4e3);
    RR_d = tf_rete*R_high_frequency;

end

if(scenario=='B')% Scenario B una rete anticipante
    
    % Scelta arbitraria
    % 1. Pulsazione di taglio nel range ammissibile [w_c_min,w_c_max]
    omega_c_star = omega_c_min*5;
    % 2. Margine di fase nel range ammissibile: [Mf_star > Mf_min]
    Mf_star = Mf_min + 5; 

    fprintf('\n==========================================================\n');
    fprintf('============[ Scelta arbitraria ]=========================\n');
    fprintf('==========================================================\n');
    fprintf('Frequenza di taglio scelta omega_c: %f\n',omega_c_star);
    fprintf('Intervallo di frequenze di taglio ammissibili: [%f,%f]\n',omega_c_min,omega_c_max);
    fprintf('Margine di fase scelto Mf_star: %f\n',Mf_star);
    fprintf('Margine di fase minimo Mf_min: %f\n',Mf_min);
    fprintf('==========================================================\n\n');
    % 3. Calcolo amplicazione richiesta dalla rete anticipatrice
    mag_omega_c_star = abs(evalfr(GG_e,j*omega_c_star)); % |G(j*omega_c_star)|
    M_star = 1/mag_omega_c_star ;% 10^(-mag_omega_c_star_db/20);

    % 4. Calcolo anticipo che la rete fornisce per raggiungere il margine di
    arg_omega_c_star = rad2deg(angle(evalfr(GG_e,j*omega_c_star))); % arg(G(j*omega_c_star))
    phi_star = Mf_star - 180 - arg_omega_c_star;

    % 5. Verifico condizioni di ammissibilità e restituisco funzioni di trasferimento
    tf_rete = rete_anticipatrice(omega_c_star,M_star,phi_star);

    % Il polo ad alta frequenza R_high_frequency lo scelgo con una duplice consegna
    %       1. Filtrare il rumore di misura ad alta frequenza, 
    %           evitando che venga amplificato dall'azione derivativa della rete di anticipo
    %           e inviato agli attuatori.
    %       2. Rendere il regolatore strettamente proprio 
    %           (numero di poli > numero di zeri), garantendone la realizzabilità fisica
    %           e un'adeguata attenuazione alle frequenze molto elevate.

    R_high_frequency = 1/(1 + s/4e3);
    fprintf('R_high_frequency: %f\n',1/4e3);
    RR_d = tf_rete*R_high_frequency;
    fprintf('==========================================================\n\n');
end

if(scenario=='C')% Scenario BB = C

    % Scelta arbitraria
    % 1. Pulsazione di taglio nel range ammissibile [w_c_min,w_c_max]
    omega_c_star = omega_c_min*30;
    % 2. Margine di fase nel range ammissibile: [Mf_star > Mf_min]
    Mf_star = Mf_min + 5; 
    
    fprintf('\n==========================================================\n');
    fprintf('============[ Scelta arbitraria ]=========================\n');
    fprintf('==========================================================\n');
    fprintf('Frequenza di taglio scelta omega_c: %f\n',omega_c_star);
    fprintf('Intervallo di frequenze di taglio ammissibili: [%f,%f]\n',omega_c_min,omega_c_max);
    fprintf('Margine di fase scelto Mf_star: %f\n',Mf_star);
    fprintf('Margine di fase minimo Mf_min: %f\n',Mf_min);
    fprintf('==========================================================\n');

    % 3. Calcolo amplicazione richiesta dalla rete anticipatrice
    mag_omega_c_star = abs(evalfr(GG_e,j*omega_c_star)); % |G(j*omega_c_star)|
    M_star = 1/mag_omega_c_star ;% 10^(-mag_omega_c_star_db/20);

    % 4. Calcolo anticipo che la rete fornisce per raggiungere il margine di
    arg_omega_c_star = rad2deg(angle(evalfr(GG_e,j*omega_c_star))); % arg(G(j*omega_c_star))
    phi_star = Mf_star - 180 - arg_omega_c_star;

    % 5. Divido equamente il carico su due reti
    M_star_1 = sqrt(M_star);
    M_star_2 = sqrt(M_star);

    phi_star_1 = phi_star/2;
    phi_star_2 = phi_star/2;
    
    % 6. Verifico condizioni di ammissibilità e restituisco funzioni di trasferimento
    tf_rete_1 = rete_anticipatrice(omega_c_star,M_star_1,phi_star_1);
    tf_rete_2 = rete_anticipatrice(omega_c_star,M_star_2,phi_star_2);
    fprintf('==========================================================\n\n');
    % Il polo ad alta frequenza R_high_frequency lo scelgo con una duplice consegna
    %       1. Filtrare il rumore di misura ad alta frequenza, 
    %           evitando che venga amplificato dall'azione derivativa della rete di anticipo
    %           e inviato agli attuatori.
    %       2. Rendere il regolatore strettamente proprio 
    %           (numero di poli > numero di zeri), garantendone la realizzabilità fisica
    %           e un'adeguata attenuazione alle frequenze molto elevate.

    R_high_frequency = 1/(1 + s/4e3);
    fprintf('R_high_frequency: %f\n',1/4e3);
    RR_d = tf_rete_1*tf_rete_2*R_high_frequency;
    fprintf('==========================================================\n\n');
end

if(scenario=='D')% Scenario D : una rete anticipatrice e una rete ritardatrice

    % Scelta arbitraria
    % 1. Pulsazione di taglio nel range ammissibile [w_c_min,w_c_max]
    omega_c_star_anticipatrice = omega_c_min*2.5;
    
    % 1. Pulsazione di taglio nel range ammissibile [w_c_min,w_c_max]
    omega_c_star_ritardatrice =  omega_c_star_anticipatrice / 1.5;

    % 2. Margine di fase nel range ammissibile: [Mf_star > Mf_min]
    Mf_star = Mf_min + 5; 

    fprintf('\n==========================================================\n');
    fprintf('============[ Scelta arbitraria ]=========================\n');
    fprintf('==========================================================\n');
    fprintf('Frequenza di taglio anticipatrice scelta omega_c: %f\n',omega_c_star_anticipatrice);
    fprintf('Frequenza di taglio ritardapatrice scelta omega_c: %f\n',omega_c_star_ritardatrice);
    fprintf('Intervallo di frequenze di taglio ammissibili: [%f,%f]\n',omega_c_min,omega_c_max);
    fprintf('Margine di fase scelto Mf_star: %f\n',Mf_star);
    fprintf('Margine di fase minimo Mf_min: %f\n',Mf_min);
    fprintf('==========================================================\n');

    % 3.1 Calcolo amplificazione richiesta dalla rete anticipatrice
    mag_omega_c_star_anticipatrice = abs(evalfr(GG_e,j*omega_c_star_anticipatrice)); % |G(j*omega_c_star)|
    M_star_anticipatrice = 1/mag_omega_c_star_anticipatrice ;% 10^(-mag_omega_c_star_db/20);

    % 3.2 Calcolo amplificazione richiesta dalla rete ritardatrice
    mag_omega_c_star_ritardatrice = abs(evalfr(GG_e,j*omega_c_star_ritardatrice)); % |G(j*omega_c_star)|
    M_star_ritardatrice = 1/mag_omega_c_star_ritardatrice;% 10^(-mag_omega_c_star_db/20);

    % 4.1 Calcolo sfasamento che la rete anticipatrice fornisce per raggiungere il margine di
    arg_omega_c_star_anticipatrice = rad2deg(angle(evalfr(GG_e,j*omega_c_star_anticipatrice))); % arg(G(j*omega_c_star))
    phi_star_anticipatrice = Mf_star - 180 - arg_omega_c_star_anticipatrice;
    
    % 4.2 Calcolo sfasamento che la rete ritardatrice fornisce per raggiungere il margine di
    arg_omega_c_star_ritardatrice = rad2deg(angle(evalfr(GG_e,j*omega_c_star_ritardatrice))); % arg(G(j*omega_c_star))
    phi_star_ritardatrice = Mf_star - 180 - arg_omega_c_star_ritardatrice;
    
    % 5. Verifico condizioni di ammissibilità e restituisco funzioni di trasferimento
    tf_rete_anticipatrice = rete_anticipatrice(omega_c_star_anticipatrice, ...
        M_star_anticipatrice,phi_star_anticipatrice);
    tf_rete_ritardatrice = rete_anticipatrice(omega_c_star_ritardatrice, ...
        M_star_ritardatrice,phi_star_ritardatrice);
    % Il polo ad alta frequenza R_high_frequency lo scelgo con una duplice consegna
    %       1. Filtrare il rumore di misura ad alta frequenza, 
    %           evitando che venga amplificato dall'azione derivativa della rete di anticipo
    %           e inviato agli attuatori.
    %       2. Rendere il regolatore strettamente proprio 
    %           (numero di poli > numero di zeri), garantendone la realizzabilità fisica
    %           e un'adeguata attenuazione alle frequenze molto elevate.

    fprintf('==========================================================\n\n');
    R_high_frequency = 1/(1 + s/4e3);
    fprintf('R_high_frequency: %f\n',1/4e3);
    RR_d =  tf_rete_anticipatrice*tf_rete_ritardatrice*R_high_frequency;

end

if(scenario=='E')% Scenario E : una rete anticipatrice e due rete ritardatrice

    

    % Scelta arbitraria
    % 1. Pulsazione di taglio nel range ammissibile [w_c_min,w_c_max]
    omega_c_star_anticipatrice = omega_c_min*2.5;

    % 1. Pulsazione di taglio nel range ammissibile [w_c_min,w_c_max]
    %omega_c_star_ritardatrice = omega_c_star_anticipatrice / 1.5;
    omega_c_star_ritardatrice = omega_c_star_anticipatrice / 1.5;

    % 2. Margine di fase nel range ammissibile: [Mf_star > Mf_min]
    Mf_star = Mf_min + 5; 

    fprintf('\n==========================================================\n');
    fprintf('============[ Scelta arbitraria ]=========================\n');
    fprintf('==========================================================\n');
    fprintf('Frequenza di taglio anticipatrice scelta omega_c: %f\n',omega_c_star_anticipatrice);
    fprintf('Frequenza di taglio ritardapatrice scelta omega_c: %f\n',omega_c_star_ritardatrice);
    fprintf('Intervallo di frequenze di taglio ammissibili: [%f,%f]\n',omega_c_min,omega_c_max);
    fprintf('Margine di fase scelto Mf_star: %f\n',Mf_star);
    fprintf('Margine di fase minimo Mf_min: %f\n',Mf_min);
    fprintf('==========================================================\n');

    % 3.1 Calcolo amplificazione richiesta dalla rete anticipatrice
    mag_omega_c_star_anticipatrice = abs(evalfr(GG_e,j*omega_c_star_anticipatrice)); % |G(j*omega_c_star)|
    M_star_anticipatrice = 1/mag_omega_c_star_anticipatrice;% 10^(-mag_omega_c_star_db/20);

    % 3.2 Calcolo amplificazione richiesta dalla rete ritardatrice
    mag_omega_c_star_ritardatrice = abs(evalfr(GG_e,j*omega_c_star_ritardatrice)); % |G(j*omega_c_star)|
    M_star_ritardatrice = 1/mag_omega_c_star_ritardatrice;% 10^(-mag_omega_c_star_db/20);

    % 4.1 Calcolo sfasamento che la rete anticipatrice fornisce per raggiungere il margine di
    arg_omega_c_star_anticipatrice = rad2deg(angle(evalfr(GG_e,j*omega_c_star_anticipatrice))); % arg(G(j*omega_c_star))
    phi_star_anticipatrice = Mf_star - 180 - arg_omega_c_star_anticipatrice;

    % 4.2 Calcolo sfasamento che la rete ritardatrice fornisce per raggiungere il margine di
    arg_omega_c_star_ritardatrice = rad2deg(angle(evalfr(GG_e,j*omega_c_star_ritardatrice))); % arg(G(j*omega_c_star))
    phi_star_ritardatrice = Mf_star - 180 - arg_omega_c_star_ritardatrice;
    
    % 5. Divido equamente il carico su due reti
    M_star_ritardatrice_1 = sqrt(M_star_ritardatrice);
    M_star_ritardatrice_2 = sqrt(M_star_ritardatrice);

    phi_star_ritardatrice_1 = phi_star_ritardatrice/2;
    phi_star_ritardatrice_2 = phi_star_ritardatrice/2;
    
    % 6. Verifico condizioni di ammissibilità e restituisco funzioni di trasferimento
    tf_rete_anticipatrice = rete_anticipatrice(omega_c_star_anticipatrice, ...
        M_star_anticipatrice,phi_star_anticipatrice);


    tf_rete_ritardatrice_1 = rete_anticipatrice(omega_c_star_ritardatrice, ...
        M_star_ritardatrice_1,phi_star_ritardatrice_1);
    tf_rete_ritardatrice_2 = rete_anticipatrice(omega_c_star_ritardatrice, ...
        M_star_ritardatrice_2,phi_star_ritardatrice_2);
    
    % Il polo ad alta frequenza R_high_frequency lo scelgo con una duplice consegna
    %       1. Filtrare il rumore di misura ad alta frequenza, 
    %           evitando che venga amplificato dall'azione derivativa della rete di anticipo
    %           e inviato agli attuatori.
    %       2. Rendere il regolatore strettamente proprio 
    %           (numero di poli > numero di zeri), garantendone la realizzabilità fisica
    %           e un'adeguata attenuazione alle frequenze molto elevate.

    fprintf('==========================================================\n\n');
    R_high_frequency = 1/(1 + s/4e3);
    fprintf('R_high_frequency: %f\n',1/4e3);
    RR_d =  tf_rete_anticipatrice*tf_rete_ritardatrice_1*tf_rete_ritardatrice_2*R_high_frequency;

    %A differenza della rete anticipatrice (che ha un limite teorico di $90^°$ di anticipo per polo/zero), 
    % una singola rete ritardatrice può realizzare un'attenuazione $\alpha_r$ teoricamente grande a piacere
    % semplicemente distanziando zero e polo ($\tau_r$ e $\alpha_r$). 
    % Concatenare più reti ritardatrici introduce ulteriori zeri e poli al di sotto di $\omega_c^*$,
    % aumentandone l'effetto di ritardo di fase residuo sulla frequenza di taglio senza alcun beneficio pratico,
    % complicando inutilmente l'ordine del regolatore.

end
RR = RR_s*RR_d;
%RR_2 = RR_s_2*RR_d; % regolatore scenario 2


LL = RR*GG;
figure(6);
hold on;
% attenuazione rumore uscita
patch(Bnd_d_x, Bnd_d_y,'r','FaceAlpha',0.2,'EdgeAlpha',0); 
% attenuazione rumore misura
patch(Bnd_n_x, Bnd_n_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);
% tempo di assestamento
patch(Bnd_Ta_x, Bnd_Ta_y,'b','FaceAlpha',0.2,'EdgeAlpha',0);
% margine di fase

margin(LL,{omega_plot_min,omega_plot_max});
grid on, zoom on;
patch(Bnd_Mf_x, Bnd_Mf_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);
% Salva in formato .fig (riapribile e modificabile in MATLAB)
%saveas(gcf, 'scenario_A.fig');

