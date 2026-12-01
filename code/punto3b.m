


%% PROGETTAZIONE del regolatori
addpath('function');
%% Regolatore statico

% Il regolatore statico o guadagno statico è la parte del controllore 
% che agisce modificando unicamente la scala delle ampiezze (il guadagno)
% del segnale d'errore, senza introdurre nuova dinamica 
% (cioè senza aggiungere polo o zeri in s=0 o nel piano complesso).
%
%   |G_e(s)| = R_s * |G(s)| = mu_s * |G(s)| => |G_e(0)| = mu_s * mu 
% 
% Il regolatore statico viene progettato per soddisfare le spercifiche a
% regime permanente o statiche:
%   1.  Precisione a regime:                            mu_s > e_star: 
%       Per garantire che l'errore a regime in risposta a un riferimento
%       a gradino soddisfi e_inf < e_star serve un guadagno d'anello a 
%       regime con un certo guadagno. In altre parole garantisce 
%       che e(t) = y(t) - w(t) a regime stazionario rientri nei limiti
%       richiesti in risposta a gradini
% 
%       |L(0)| circa |G_e(s)|   =  mu_s * mu  > mu_s_errore 
%                               => mu_s > (mu_s_errore/mu)
%
%   2.  Attenuazione dei distrubi a basse frequenze:    |mu_s|dB > A_d
%       Per garantire che l'attenuazione del rumore in uscita mu_s deve
%       tale che |L(j omega(d))| sia abbastanza grande
%        
%       |mu_s*mu(d_max)|dB > A_d => mu_s > (10^(A_d/20))/mu(d_max)
%
%   Per motivi di robustezza si prende il maggiore tra i due

mu_s_error = (DD_star+WW_star)/e_star;
mu_s_dist  = 10^(A_d/20);

% Guadagno statico (Modulo di Bode in pulsazione critica) dell'impianto
G_0 = abs(evalfr(GG,0));

% Modulo dell'impianto alla frequenza massima del disturbo
G_omega_d_MAX = abs(evalfr(GG,j*omega_d_MAX)); 

%guadagno regolatore statico
RR_s = max(mu_s_error/G_0,mu_s_dist/G_omega_d_MAX); 
% SECONDO SCENARIO DI REGOLATORE e_inf = 0
% RR_s_2 = RR_s/s; 

% qusto caso aiuta nel ammplicare ed evitare i disturbi a basse frequenze
% pero fa calare di 20 db il mio guadagno che mi disturba alle alte
% frequenze?

% Effetti sul diagramma di Bode:
% 1.    Trasla verticalmente la curva del modulo di |L(jw)|db du 20 log_10 mu_s dB. 
%       1.1.    Se (mu_s > 1) la curva sale 
%       1.2.    Se (mu_s < 1) la curva scende 
% 2.1   Se (mu_s > 0) non altera la forma del diagramma di fase
% 2.2   Se (mu_s < 0) sfaserebbe di -180, ma non si prende mai  
 
%% Modello esteso: nuova rappresentazione del sistema [Da decommentare stampa]
figure(3);
GG_e = RR_s*GG;
%GG_e_2 = RR_s_2*GG; SCENARIO errore a 0
hold on;
% attenuazione rumore uscita
patch(Bnd_d_x, Bnd_d_y,'r','FaceAlpha',0.2,'EdgeAlpha',0); 
% attenuazione rumore misura
patch(Bnd_n_x, Bnd_n_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);
% tempo di assestamento ??
patch(Bnd_Ta_x, Bnd_Ta_y,'b','FaceAlpha',0.2,'EdgeAlpha',0);
% margine di fase

margin(GG_e,{omega_plot_min,omega_plot_max});
patch(Bnd_Mf_x, Bnd_Mf_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);
grid on, zoom on;

%% Regolatore dinamico

%% Teoria

% Il regolatore dinamico è la parte del controllore 
% che agisce modificando la forma delle curve (loopshapinh)
% con l'obbiettivo di rispettare le specifiche mappate sul diagramma di bode.
% 
% Il regolatore è composto da reti correttrici (anticipatrice, attenuatrice, etc)
% con guadagno unitario in continua R_d(s) = 1 (specie se il guadagno statico è fissato)
%
% La progettazione del regolatore di R_d(s) ha tre obbiettivi:
%   1.  Imporre che l'attraversamento L(j omega_c) = 1 avvenga 
%       per una pulsazione critica fuori dall'area proibità
%       individuata dalla secifica sul margine di fase
%   2.  Scegliere un margine di fase che rispetti la robustezza minima
%       indicata dalle specifiche sul margine di fase 
%   3.  Garantire una certa attenuazione e pendenza di L(s) tale che a 
%       pulsazioni elevate vengano rispettati i vincoli di attenuazione del
%       rumore
%

% Scenari risoluzione a tentativi:
% Analisi:  
% Si considera l'intervallo di pulsazioni critiche ammissibili
% individuato dalla specifica sul margine di fase e dalla
% sovraelongazione.             I_omega = [omega_c_min, omega_c_max]
% 
% Scenario A: 
%   Si osserva 'che esiste' una sottointervallo di I_omegain cui il 
%   modulo del modello esteso è maggiore di 0dB.
%   
% Scenario B:
%   Si osserva 'che non esiste' una sottointervallo di I_omega in cui il 
%   modulo del modello esteso è maggiore di 0dB.
%
% Soluzione
% Scenario A: 
%   Si attenua il diagramma delle ampiezze (traslazione verso il basso)
%   in modo che omega_c ricada nel sotto intervallo I_omega, alterando il
%   meno possibile la fase. In pratica si procede:
%       1.  se mu è 'libero', ovvero non è presente un regolatore statico, 
%       allora si sceglie un mu_d addatto all'attenuazione richiesta.
%       Sia omega_cd la pulsazione che si vuole essere critica, allora
%       
%       R_d(s) = mu_d = 10^{-|G(j*omega_cd)|_dB/20}
%
%       2.  se mu_d è 'bloccato', ovvero vincolato dalla scelta di mu_s, allora
%       si attenua mediante l'inserimento di poli e zeri in R_d(s), ovvero
%       contributi dinamici, come la rete di ritardatrice. 
%       Il funzionamento della rete è determinato da alpha e tau che
%       vengono scelti attraverso il Tuning approssimato o le formule
%       di approssimazione.
%       
%       Rete ritardatrice(Lag Network): 
%           R_d(s)= (1+alpha*tau*s)/(1+tau*s)   0 < alpha < 1 
% 
% Scenario B:
%   Si anticipa il diagramma della fase (aumentare la fase) nell'intervallo 
%   individuato dalle pulsazioni critiche minime e massime in modo che il
%   vincolo sul margine di fase sia rispettato; amplificando il meno possibile l'ampiezza.
%   In pratica si procede:
%       1.  Si anticipa la fase di G_e(s) con la rete di ritardatrice. 
%       Il funzionamento della rete è determinato da alpha e tau che
%       vengono scelti attraverso il Tuning approssimato o le formule
%       di approssimazione.
%        
%       Rete anticipatrice(Lead Network): 
%           R_d(s)= (1+alpha*tau*s)/(1+tau*s)   0 < alpha < 1
%       
%       2.1 Se applicando la rete anticipatrice otteniamo una pulsazione di
%       tagli che rispetta le specifiche sul margine di fase, abbiamo
%       finito.
%
%       2.2 Se applicando la rete anticipatrice e otteniamo una pulsazione di
%       tagli che non rispetta le specifiche sul margine di fase, xi
%       ritroviamo nello scenario A.
%
%

% Rete ritardatrice: La rete ritardatrice è un compensatore dinamico la cui
% funzione di trasferimento presenta un polo a -1/tau e uno zero a
% -1/alpha_tau a frequenze superiori (0 < alpha < 1).
% 
% Comportamento del modulo: L'effetto principale della rete è abbassare
%   il guadagno della funzione ad anello di un fattore alpha_dB a frequenze medio alte. 
%   Viene impiegata per ridurre la frequenza di taglio w_c di L(s), portando 
%   il margine di fase desiderato senza dover diminuire il guadagno statico.
%
% Comportamento della fase: La rete introduce un ritardo di fase negativo 
%   (sfasamento sgradito) nell'intervallo di frequenze compreso tra il polo e lo zero.
%   Per evitare di erodere il margine di fase in corrispondenza della nuova
%   frequenza di taglio w_c_star, la rete viene dimensionata posizionando 
%   lo zero a frequenze sufficientemente basse rispetto a  w_c_star
%   (tuning approssimato, omega_z =< omega_c_Star/10,  o tramite formule di inversione), 
%   così da sfruttare solo l'attenuazione di ampiezza restituendo
%   una fase residua pressoché nulla 
%
%
%   Formule di inversione(ritardatrice):
%       Obbiettivo. Scegliere alpha e tau in modo che alla pulsazione 
%       w_c_star desiderata, tale che  (L(jw_c_star)) = 0, valga:
%           1.  L(jw_c_star) attenuata di 0 < M_star < 1
%           2.  L(jw_c_star) sfasata di -90° < phi_star < 0
%
%       Procedimento:
%           1.  Scegliere omega_c_star
%           2.  Ricavare M_f_star dalle specifiche
%           3.  Calcoalre M_star    M_star   = 10^{-|G(j*omega_c_star)|_dB/20}
%               Da                  |G_e(jw_c_star)|_dB + 20 log(M_star) = 0
%           4.  Calcolare phi_star  phi_star = M_f_star - 180° - arg(G_e(jw_c_star))
%               Da                  M_f_star = 180° + arg(G_e(jw_c_star)) + phi_star
%           5.  Verificare condizioni necessarie
%               5.1     0 < M_star < 1  
%               5.2     -90° < phi_star < 0
%               5.3     M_star < cos phi_star
%           6. Calcolare tau, alpha_tau e alpha
%               6.1     tau = (cosd(phi_star)-1/M_star)/(omega_c_star*sind(phi_star));
%               6.2     alpha_tau = (M_star - cosd(phi_star))/(omega_c_star*sind(phi_star));
%   
%   

% Rete anticipatrice: La rete anticipatrice è un compensatore dinamico la cui
% funzione di trasferimento presenta un zero a -1/tau e uno polo a
% -1/alpha_tau a frequenze superiori (0 < alpha < 1).
% 
% Comportamento della fase: L'effetto principale della rete è anticipatrice 
%   la fase della funzione ad anello di un fattore asin((1-alpha)/(1+alpha))
%   a frequenze di picco, valore medio tra polo e zero, 1/(tau*sqrt(alpha)). 
%   Viene impiegata per anticipare la frequenza di taglio w_c di L(s), portando 
%   la frequenze di taglio nell'intervallo individuato dalle specifiche 
%   sul margine di fase.
%
% Comportamento del modulo: La rete introduce un amplificazione sgradita 
%   nell'intervallo di frequenze compreso tra il polo e lo zero.
%   Per evitare di amplificare il rumore in uscita in corrispondenza della 
%   sua banda caratteristica, la rete viene dimensionata posizionando 
%   il polo a frequenze sufficientemente basse rispetto a  w_c_star
%   (tramite formule di inversione), così da sfruttare solo l'anticipazione 
%   della fase restituendo una modulo residuo pressoché invariato. 
%
%   Formule di inversione(ritardatrice):
%       Obbiettivo. Scegliere alpha e tau in modo che alla pulsazione 
%       w_c_star desiderata, tale che  (L(jw_c_star)) = 0, valga:
%           1.  L(jw_c_star) amplificata di 1 < M_star 
%           2.  L(jw_c_star) anticipata di 0 < phi_star < 90
%
%      Procedimento:
%           1.  Scegliere omega_c_star
%           2.  Ricavare M_f_star dalle specifiche
%           3.  Calcoalre M_star    M_star   = 10^{-|G(j*omega_c_star)|_dB/20}
%               Da                  |G_e(jw_c_star)|_dB + 20 log(M_star) = 0
%           4.  Calcolare phi_star  phi_star = M_f_star - 180° - arg(G_e(jw_c_star))
%               Da                  M_f_star = 180° + arg(G_e(jw_c_star)) + phi_star
%           5.  Verificare condizioni necessarie
%               5.1     1 < M_star  
%               5.2     0° < phi_star < 90°
%               5.3     1/M_star < cos phi_star
%           6. Calcolare tau, alpha_tau e alpha
%               6.1     tau = (M_star - cosd(phi_star))/(omega_c_star*sind(phi_star));
%               6.2     alpha_tau = (cosd(phi_star) - 1/M_star)/(omega_c_star*sind(phi_star));
%   

% Ricapitalando: 
%   Tuning approssimato
%   Si utilizza il tuning approssimato per una progettazione rapida 
%   con una buona robustezza grafica: posizionando lo zero della rete una decade
%   prima della frequenza di taglio (w_c_star), riduce al minimo l'effetto
%   del ritardo di fase residuo, ma non lo elimina, perciò richiede
%   di aggiungere un piccolo margine di sicurezza preventivo sulla fase.
%   
%   Formule di inversione
%   Si utilizzano le formule di inversione per una progettazione rigida e precisa 
%   in cui le specifiche di margine di fase e frequenza di taglio sono 
%   precise e senza tolleranze: calcolano analiticamente la coppia di parametri
%   esatta per soddisfare i vincoli al millesimo, ma richiedono la verifica 
%   preventiva di fattibilità matematica.

scenario='A';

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
figure(4);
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
saveas(gcf, 'scenario_A.fig');
%


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Verificare che la funzione d'anello LL non violi le zone proibite %%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
WW=WW_star;
% Funzione di sensitività complementare
FF = LL/(1+LL);

% Risposta al gradino
figure(5);

T_simulation = 2*T_star;
[y_step,t_step] = step(WW*FF, T_simulation);
plot(t_step,y_step,'b');
grid on, zoom on, hold on;



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Calcolare e graficare risposta a gradino sistema retroazionato %%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%zone proibite S% e T_a nel dominio del tempo
LV = evalfr(WW*FF,0);


% vincolo sovraelongazione
patch([0,T_simulation,T_simulation,0],[LV*(1+S_star/100),LV*(1+S_star/100),LV*2,LV*2],'r','FaceAlpha',0.3,'EdgeAlpha',0.5);

% vincolo tempo di assestamento all'1%
patch([T_star,T_simulation,T_simulation,T_star],[LV*(1-0.05),LV*(1-0.05),0,0],'g','FaceAlpha',0.1,'EdgeAlpha',0.5);
patch([T_star,T_simulation,T_simulation,T_star],[LV*(1+0.05),LV*(1+0.05),LV*2,LV*2],'g','FaceAlpha',0.1,'EdgeAlpha',0.1);


ylim([0,LV*2]);

Legend_step = ["Risposta al gradino"; "Vincolo sovraelongazione"; "Vincolo tempo di assestamento"];
legend(Legend_step);

