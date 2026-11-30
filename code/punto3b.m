%% PROGETTAZIONE del regolatori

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

% Effetti sul diagramma di Bode:
% 1.    Trasla verticalmente la curva del modulo di |L(jw)|db du 20 log_10 mu_s dB. 
%       1.1.    Se (mu_s > 1) la curva sale 
%       1.2.    Se (mu_s < 1) la curva scende 
% 2.1   Se (mu_s > 0) non altera la forma del diagramma di fase
% 2.2   Se (mu_s < 0) sfaserebbe di -180, ma non si prende mai  
 
%% Modello esteso: nuova rappresentazione del sistema
figure(3);
GG_e = RR_s*GG;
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

scenario='E';
if(scenario=='A')% Scenario A : una rete ritardante

    % Scelta arbitraria
    % 1. Pulsazione di taglio nel range ammissibile [w_c_min,w_c_max]
    omega_c_star = omega_c_min+0.0001;
    % 2. Margine di fase nel range ammissibile: [Mf_star > Mf_min]
    Mf_star = Mf_min + 1; 


    % 3. Calcolo amplicazione richiesta dalla rete anticipatrice
    mag_omega_c_star = abs(evalfr(GG_e,j*omega_c_star)); % |G(j*omega_c_star)|
    M_star = 1/mag_omega_c_star ;% 10^(-mag_omega_c_star_db/20);

    % 4. Calcolo anticipo che la rete fornisce per raggiungere il margine di
    arg_omega_c_star = rad2deg(angle(evalfr(GG_e,j*omega_c_star))); % arg(G(j*omega_c_star))
    phi_star = Mf_star - 180 - arg_omega_c_star;

    % 5. Verifico condizioni di ammissibilità
    % Condizioni:
    %   1. Condizione su fase       : -90 < phi_star < 0
    %   2. Condizione su modulo     : 0 < M_star < 1 
    %   2. Condizione fondamentale  : M_star < cosd(phi_star) 

    fprintf('==========================================================\n');
    fprintf('============[ Scelta arbitraria ]=========================\n');
    fprintf('==========================================================\n');
    fprintf('Frequenza di taglio scelta omega_c: %f\n',omega_c_star);
    fprintf('Intervallo di frequenze di taglio ammissibili: [%f,%f]\n',omega_c_min,omega_c_max);
    fprintf('Margine di fase scelto Mf_star: %f\n',Mf_star);
    fprintf('Margine di fase minimo Mf_min: %f\n',Mf_min);
    fprintf('==========================================================\n');
    fprintf('=======[Caratteristiche rete ritardatrice ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Amplificazione a omega_c_star ([%f]): %f\n',omega_c_star,M_star);
    fprintf('Sfasamento a omega_c_star ([%f])    : %f\n',omega_c_star,phi_star);
    fprintf('==========================================================\n');
    fprintf('==============[Condizioni di ammissibilità ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Condizione su fase         : -90 < phi_star ([%f]) < 0°\n',phi_star);
    fprintf('Condizione su modulo       : 0   < M_star   ([%f]) < 1\n',M_star);
    fprintf('Condizione fondamentale    : M_star ([%f]) < cosd(phi_star) ([%f])\n',M_star,cosd(phi_star));

    if  M_star <0 || M_star> 1
        fprintf('M_star minore di 0 o maggiore di 1: %f\n',M_star);
        return;
    end
    if phi_star <-rad2deg(pi/2) || phi_star >0
        fprintf('Phi_star minore di 0 o maggiore di 90°: %f\n',phi_star);
        return;
    end

    %formule di inversione e controllo sui parametri trovati
    tau = (cosd(phi_star)-1/M_star)/(omega_c_star*sind(phi_star));
    alpha_tau = (M_star - cosd(phi_star))/(omega_c_star*sind(phi_star));

    alpha = alpha_tau / tau; %ovvia 
    if min(tau,alpha) < 0
        fprintf('Valori negativi - alpha: %f; tau: %f\n',alpha,tau);
        return;
    end

    % Il polo ad alta frequenza R_high_frequency lo scelgo con una duplice consegna
    %       1. Filtrare il rumore di misura ad alta frequenza, 
    %           evitando che venga amplificato dall'azione derivativa della rete di anticipo
    %           e inviato agli attuatori.
    %       2. Rendere il regolatore strettamente proprio 
    %           (numero di poli > numero di zeri), garantendone la realizzabilità fisica
    %           e un'adeguata attenuazione alle frequenze molto elevate.

    R_high_frequency = 1/(1 + s/4e3);
    fprintf('R_high_frequency: %f\n',1/4e3);
    RR_d = (1 + alpha * tau*s)/(1 + tau*s)*R_high_frequency;

end
if(scenario=='B')% Scenario B una rete anticipante
    
    % Scelta arbitraria
    % 1. Pulsazione di taglio nel range ammissibile [w_c_min,w_c_max]
    omega_c_star = omega_c_min*5;
    % 2. Margine di fase nel range ammissibile: [Mf_star > Mf_min]
    Mf_star = Mf_min + 1; 


    % 3. Calcolo amplicazione richiesta dalla rete anticipatrice
    mag_omega_c_star = abs(evalfr(GG_e,j*omega_c_star)); % |G(j*omega_c_star)|
    M_star = 1/mag_omega_c_star ;% 10^(-mag_omega_c_star_db/20);

    % 4. Calcolo anticipo che la rete fornisce per raggiungere il margine di
    arg_omega_c_star = rad2deg(angle(evalfr(GG_e,j*omega_c_star))); % arg(G(j*omega_c_star))
    phi_star = Mf_star - 180 - arg_omega_c_star;

    % 5. Verifico condizioni di ammissibilità
    % Condizioni:
    %   1. Condizione su fase       : 0 < phi_star < 90
    %   2. Condizione su modulo     : 1 < M_star 
    %   2. Condizione fondamentale  : M_star*cosd(phi_star) > 1

    fprintf('\n==========================================================\n');
    fprintf('============[ Scelta arbitraria ]=========================\n');
    fprintf('==========================================================\n');
    fprintf('Frequenza di taglio scelta omega_c: %f\n',omega_c_star);
    fprintf('Intervallo di frequenze di taglio ammissibili: [%f,%f]\n',omega_c_min,omega_c_max);
    fprintf('Margine di fase scelto Mf_star: %f\n',Mf_star);
    fprintf('Margine di fase minimo Mf_min: %f\n',Mf_min);
    fprintf('==========================================================\n');
    fprintf('=======[Caratteristiche rete anticipatrice ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Amplificazione a omega_c_star ([%f]): %f\n',omega_c_star,M_star);
    fprintf('Sfasamento a omega_c_star ([%f])    : %f\n',omega_c_star,phi_star);
    fprintf('==========================================================\n');
    fprintf('==============[Condizioni di ammissibilità ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Condizione su fase         : 0° < phi_star ([%f]) < 90°\n',phi_star);
    fprintf('Condizione su modulo       : 1  < M_star   ([%f])\n',M_star);
    fprintf('Condizione fondamentale    : 1  < M_star*cosd(phi_star) = ([%f])\n',(M_star*cosd(phi_star)));
    fprintf('==========================================================\n');
    if M_star < 1
        fprintf('M_star minore di 1: %f\n',M_star);
        return;
    end
    if phi_star <0 || phi_star > rad2deg(pi/2)
        fprintf('Phi_star minore di 0 o maggiore di 90°: %f\n',phi_star);
        return;
    end


    %formule di inversione e controllo sui parametri trovati
    tau = (M_star - cosd(phi_star))/(omega_c_star*sind(phi_star));
    alpha_tau = (cosd(phi_star) - 1/M_star)/(omega_c_star*sind(phi_star));

    alpha = alpha_tau / tau; %ovvia 
    if min(tau,alpha) < 0
        fprintf('Valori negativi - alpha: %f; tau: %f\n',alpha,tau);
        return;
    end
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
    RR_d = (1 + tau*s)/(1 + alpha *tau*s)*R_high_frequency;
    fprintf('==========================================================\n\n');
end

if(scenario=='C')% Scenario BB = C

    % Scelta arbitraria
    % 1. Pulsazione di taglio nel range ammissibile [w_c_min,w_c_max]
    omega_c_star = omega_c_min*30;
    % 2. Margine di fase nel range ammissibile: [Mf_star > Mf_min]
    Mf_star = Mf_min + 1; 
    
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

%!! % 5. Divido equamente il carico su due reti
    M_star_1 = sqrt(M_star);
    M_star_2 = sqrt(M_star);

    phi_star_1 = phi_star/2;
    phi_star_2 = phi_star/2;

    % 6. Verifico condizioni di ammissibilità per singola rete
    % Condizioni:
    %   1. Condizione su fase       : 0 < phi_star_x < 90
    %   2. Condizione su modulo     : 1 < M_star_x 
    %   2. Condizione fondamentale  : M_star_x*cosd(phi_star_x) > 1

    fprintf('==========================================================\n');
    fprintf('=======[Caratteristiche rete 1/2 anticipatrice ]=============\n');
    fprintf('==========================================================\n');
    fprintf('Amplificazione a omega_c_star ([%f]): %f\n',omega_c_star,M_star_1);
    fprintf('Sfasamento a omega_c_star ([%f])    : %f\n',omega_c_star,phi_star_1);
    fprintf('==========================================================\n');
    fprintf('==============[Condizioni di ammissibilità ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Condizione su fase         : 0° < phi_star ([%f]) < 90°\n',phi_star_1);
    fprintf('Condizione su modulo       : 1  < M_star   ([%f])\n',M_star_1);
    fprintf('Condizione fondamentale    : 1  < M_star*cosd(phi_star) = ([%f])\n',(M_star_1*cosd(phi_star_1)));
    fprintf('==========================================================\n');
    
    if M_star_1 < 1
        fprintf('M_star_x minore di 1: %f\n',M_star_1);
        return;
    end
    if phi_star_1 <0 || phi_star_1 > rad2deg(pi/2)
        fprintf('Phi_star_x minore di 0 o maggiore di 90°: %f\n',phi_star_1);
        return;
    end


    %formule di inversione e controllo sui parametri trovati
    tau = (M_star_1 - cosd(phi_star_1))/(omega_c_star*sind(phi_star_1));
    alpha_tau = (cosd(phi_star_1) - 1/M_star)/(omega_c_star*sind(phi_star_1));

    alpha = alpha_tau / tau; %ovvia 
    if min(tau,alpha) < 0
        fprintf('Valori negativi - alpha: %f; tau: %f\n',alpha,tau);
        return;
    end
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
    RR_d = ((1 + tau*s)/(1 + alpha * tau*s))^2*R_high_frequency;
    fprintf('==========================================================\n\n');
end

if(scenario=='D')% Scenario D : una rete anticipatrice e una rete ritardatrice

    % Prima rete anticipatrice

    % Scelta arbitraria
    % 1. Pulsazione di taglio nel range ammissibile [w_c_min,w_c_max]
    omega_c_star = omega_c_min*5;
    % 2. Margine di fase nel range ammissibile: [Mf_star > Mf_min]
    Mf_star = Mf_min + 1; 


    % 3. Calcolo amplicazione richiesta dalla rete anticipatrice
    mag_omega_c_star = abs(evalfr(GG_e,j*omega_c_star)); % |G(j*omega_c_star)|
    M_star = 1/mag_omega_c_star ;% 10^(-mag_omega_c_star_db/20);

    % 4. Calcolo anticipo che la rete fornisce per raggiungere il margine di
    arg_omega_c_star = rad2deg(angle(evalfr(GG_e,j*omega_c_star))); % arg(G(j*omega_c_star))
    phi_star = Mf_star - 180 - arg_omega_c_star;

    % 5. Verifico condizioni di ammissibilità
    % Condizioni:
    %   1. Condizione su fase       : 0 < phi_star < 90
    %   2. Condizione su modulo     : 1 < M_star 
    %   2. Condizione fondamentale  : M_star*cosd(phi_star) > 1

    fprintf('\n==========================================================\n');
    fprintf('============[ Scelta arbitraria ]=========================\n');
    fprintf('==========================================================\n');
    fprintf('Frequenza di taglio scelta omega_c: %f\n',omega_c_star);
    fprintf('Intervallo di frequenze di taglio ammissibili: [%f,%f]\n',omega_c_min,omega_c_max);
    fprintf('Margine di fase scelto Mf_star: %f\n',Mf_star);
    fprintf('Margine di fase minimo Mf_min: %f\n',Mf_min);
    fprintf('==========================================================\n');
    fprintf('=======[Caratteristiche rete anticipatrice ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Amplificazione a omega_c_star ([%f]): %f\n',omega_c_star,M_star);
    fprintf('Sfasamento a omega_c_star ([%f])    : %f\n',omega_c_star,phi_star);
    fprintf('==========================================================\n');
    fprintf('==============[Condizioni di ammissibilità ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Condizione su fase         : 0° < phi_star ([%f]) < 90°\n',phi_star);
    fprintf('Condizione su modulo       : 1  < M_star   ([%f])\n',M_star);
    fprintf('Condizione fondamentale    : 1  < M_star*cosd(phi_star) = ([%f])\n',(M_star*cosd(phi_star)));
    fprintf('==========================================================\n');
    if M_star < 1
        fprintf('M_star minore di 1: %f\n',M_star);
        return;
    end
    if phi_star <0 || phi_star > rad2deg(pi/2)
        fprintf('Phi_star minore di 0 o maggiore di 90°: %f\n',phi_star);
        return;
    end


    %formule di inversione e controllo sui parametri trovati
    tau = (M_star - cosd(phi_star))/(omega_c_star*sind(phi_star));
    alpha_tau = (cosd(phi_star) - 1/M_star)/(omega_c_star*sind(phi_star));

    alpha = alpha_tau / tau; %ovvia 
    if min(tau,alpha) < 0
        fprintf('Valori negativi - alpha: %f; tau: %f\n',alpha,tau);
        return;
    end
    fprintf('==========================================================\n\n');
    
    
    
    % Seconda rete ritardatrice

    % Scelta arbitraria
    % 1. Pulsazione di taglio nel range ammissibile [w_c_min,w_c_max]
    omega_c_star_2 = omega_c_star; %più bassa rispetto a quella della prima rete
    % 2. Margine di fase nel range ammissibile: [Mf_star > Mf_min]
    Mf_star_2 = Mf_star; 


    % 3. Calcolo amplicazione richiesta dalla rete anticipatrice
    mag_omega_c_star_2 = abs(evalfr(GG_e,j*omega_c_star_2)); % |G(j*omega_c_star)|
    M_star_2 = 1/mag_omega_c_star_2 ;% 10^(-mag_omega_c_star_db/20);

    % 4. Calcolo anticipo che la rete fornisce per raggiungere il margine di
    arg_omega_c_star_2 = rad2deg(angle(evalfr(GG_e,j*omega_c_star_2))); % arg(G(j*omega_c_star))
    phi_star_2 = Mf_star_2 - 180 - arg_omega_c_star_2;

    % 5. Verifico condizioni di ammissibilità
    % Condizioni:
    %   1. Condizione su fase       : -90 < phi_star < 0
    %   2. Condizione su modulo     : 0 < M_star < 1 
    %   2. Condizione fondamentale  : M_star < cosd(phi_star) 

    fprintf('==========================================================\n');
    fprintf('============[ Scelta arbitraria ]=========================\n');
    fprintf('==========================================================\n');
    fprintf('Frequenza di taglio scelta omega_c: %f\n',omega_c_star_2);
    fprintf('Intervallo di frequenze di taglio ammissibili: [%f,%f]\n',omega_c_min,omega_c_max);
    fprintf('Margine di fase scelto Mf_star: %f\n',Mf_star_2);
    fprintf('Margine di fase minimo Mf_min: %f\n',Mf_min);
    fprintf('==========================================================\n');
    fprintf('=======[Caratteristiche rete ritardatrice ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Amplificazione a omega_c_star ([%f]): %f\n',omega_c_star,M_star_2);
    fprintf('Sfasamento a omega_c_star ([%f])    : %f\n',omega_c_star,phi_star_2);
    fprintf('==========================================================\n');
    fprintf('==============[Condizioni di ammissibilità ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Condizione su fase         : -90 < phi_star ([%f]) < 0°\n',phi_star_2);
    fprintf('Condizione su modulo       : 0   < M_star   ([%f]) < 1\n',M_star_2);
    fprintf('Condizione fondamentale    : M_star ([%f]) < cosd(phi_star) ([%f])\n',M_star_2,cosd(phi_star_2));

    if  M_star_2 <0 || M_star_2> 1
        fprintf('M_star minore di 0 o maggiore di 1: %f\n',M_star_2);
        return;
    end
    if phi_star_2 <-rad2deg(pi/2) || phi_star_2 >0
        fprintf('Phi_star minore di 0 o maggiore di 90°: %f\n',phi_star_2);
        return;
    end

    %formule di inversione e controllo sui parametri trovati
    tau_2 = (cosd(phi_star_2)-1/M_star_2)/(omega_c_star_2*sind(phi_star_2));
    alpha_tau_2 = (M_star_2 - cosd(phi_star_2))/(omega_c_star_2*sind(phi_star_2));

    alpha_2 = alpha_tau_2 / tau_2; %ovvia 
    if min(tau_2,alpha_2) < 0
        fprintf('Valori negativi - alpha: %f; tau: %f\n',alpha_2,tau_2);
        return;
    end

    % Il polo ad alta frequenza R_high_frequency lo scelgo con una duplice consegna
    %       1. Filtrare il rumore di misura ad alta frequenza, 
    %           evitando che venga amplificato dall'azione derivativa della rete di anticipo
    %           e inviato agli attuatori.
    %       2. Rendere il regolatore strettamente proprio 
    %           (numero di poli > numero di zeri), garantendone la realizzabilità fisica
    %           e un'adeguata attenuazione alle frequenze molto elevate.

    R_high_frequency = 1/(1 + s/4e3);
    fprintf('R_high_frequency: %f\n',1/4e3);
    RR_d = ((1 + tau*s)/(1 + alpha * tau*s))*((1 + alpha_2*tau*s)/(1 + tau_2*s))*R_high_frequency;


end

if(scenario=='E')% Scenario E : una rete anticipatrice e due rete ritardatrice

    % Prima rete anticipatrice
    
    % Scelta arbitraria
    % 1. Pulsazione di taglio nel range ammissibile [w_c_min,w_c_max]
    omega_c_star = omega_c_min*30;
    % 2. Margine di fase nel range ammissibile: [Mf_star > Mf_min]
    Mf_star = Mf_min + 1; 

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

    % 5. Verifico condizioni di ammissibilità
    % Condizioni:
    %   1. Condizione su fase       : 0 < phi_star < 90
    %   2. Condizione su modulo     : 1 < M_star 
    %   2. Condizione fondamentale  : M_star*cosd(phi_star) > 1

    
    fprintf('==========================================================\n');
    fprintf('=======[Caratteristiche rete anticipatrice ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Amplificazione a omega_c_star ([%f]): %f\n',omega_c_star,M_star);
    fprintf('Sfasamento a omega_c_star ([%f])    : %f\n',omega_c_star,phi_star);
    fprintf('==========================================================\n');
    fprintf('==============[Condizioni di ammissibilità ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Condizione su fase         : 0° < phi_star ([%f]) < 90°\n',phi_star);
    fprintf('Condizione su modulo       : 1  < M_star   ([%f])\n',M_star);
    fprintf('Condizione fondamentale    : 1  < M_star*cosd(phi_star) = ([%f])\n',(M_star*cosd(phi_star)));
    fprintf('==========================================================\n');
    if M_star < 1
        fprintf('M_star minore di 1: %f\n',M_star);
        return;
    end
    if phi_star <0 || phi_star > rad2deg(pi/2)
        fprintf('Phi_star minore di 0 o maggiore di 90°: %f\n',phi_star);
        return;
    end


    %formule di inversione e controllo sui parametri trovati
    tau = (M_star - cosd(phi_star))/(omega_c_star*sind(phi_star));
    alpha_tau = (cosd(phi_star) - 1/M_star)/(omega_c_star*sind(phi_star));

    alpha = alpha_tau / tau; %ovvia 
    if min(tau,alpha) < 0
        fprintf('Valori negativi - alpha: %f; tau: %f\n',alpha,tau);
        return;
    end
    fprintf('==========================================================\n\n');
    
    
    
    % Seconde rete ritardatrice
  
    omega_c_star_2 = omega_c_star/10-15;
    % 3. Calcolo amplicazione richiesta dalla rete anticipatrice
    mag_omega_c_star_2 = abs(evalfr(GG_e,j*omega_c_star_2)); % |G(j*omega_c_star)|
    M_star_2 = 1/mag_omega_c_star_2 ;% 10^(-mag_omega_c_star_db/20);

    % 4. Calcolo anticipo che la rete fornisce per raggiungere il margine di
    arg_omega_c_star_2 = rad2deg(angle(evalfr(GG_e,j*omega_c_star_2))); % arg(G(j*omega_c_star))
    phi_star_2 = Mf_star - 180 - arg_omega_c_star_2;

    %!! % 5. Divido equamente il carico su due reti
    M_star_2_1 = sqrt(M_star_2);
    M_star_2_2 = sqrt(M_star_2);

    phi_star_2_1 = phi_star_2/2;
    phi_star_2_2 = phi_star_2/2;

  
    % 5. Verifico condizioni di ammissibilità
    % Condizioni:
    %   1. Condizione su fase       : -90 < phi_star < 0
    %   2. Condizione su modulo     : 0 < M_star < 1 
    %   2. Condizione fondamentale  : M_star < cosd(phi_star) 

    
    fprintf('==========================================================\n');
    fprintf('=======[Caratteristiche rete 1/2 ritardatrice ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Amplificazione a omega_c_star ([%f]): %f\n',omega_c_star_2,M_star_2_2);
    fprintf('Sfasamento a omega_c_star ([%f])    : %f\n',omega_c_star_2,phi_star_2_2);
    fprintf('==========================================================\n');
    fprintf('==============[Condizioni di ammissibilità ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Condizione su fase         : -90 < phi_star ([%f]) < 0°\n',phi_star_2_2);
    fprintf('Condizione su modulo       : 0   < M_star   ([%f]) < 1\n',M_star_2_2);
    fprintf('Condizione fondamentale    : M_star ([%f]) < cosd(phi_star) ([%f])\n',M_star_2_2,cosd(phi_star_2_2));

    if  M_star_2_2 <0 || M_star_2_2> 1
        fprintf('M_star_2_2 minore di 0 o maggiore di 1: %f\n',M_star_2_2);
        return;
    end
    if phi_star_2_2 <-rad2deg(pi/2) || phi_star_2_2 >0
        fprintf('Phi_star_2_2 minore di 0 o maggiore di 90°: %f\n',phi_star_2_2);
        return;
    end

    %formule di inversione e controllo sui parametri trovati
    tau_2 = (cosd(phi_star_2_2)-1/M_star_2_2)/(omega_c_star_2*sind(phi_star_2_2));
    alpha_tau_2 = (M_star_2_2 - cosd(phi_star_2_2))/(omega_c_star_2*sind(phi_star_2_2));

    alpha_2 = alpha_tau_2 / tau_2; %ovvia 
    if min(tau_2,alpha_2) < 0
        fprintf('Valori negativi - alpha: %f; tau: %f\n',alpha_2,tau_2);
        return;
    end

    % Il polo ad alta frequenza R_high_frequency lo scelgo con una duplice consegna
    %       1. Filtrare il rumore di misura ad alta frequenza, 
    %           evitando che venga amplificato dall'azione derivativa della rete di anticipo
    %           e inviato agli attuatori.
    %       2. Rendere il regolatore strettamente proprio 
    %           (numero di poli > numero di zeri), garantendone la realizzabilità fisica
    %           e un'adeguata attenuazione alle frequenze molto elevate.

    R_high_frequency = 1/(1 + s/4e3);
    fprintf('R_high_frequency: %f\n',1/4e3);
    RR_d = ((1 + tau*s)/(1 + alpha * tau*s))*(((1 + alpha_2*tau*s)/(1 + tau_2*s))^2)*R_high_frequency;


end
RR = RR_s*RR_d;

LL = RR*GG; % funzione di anello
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
%