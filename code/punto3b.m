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

margin(GG_e,{omega_plot_min,omega_plot_max});
grid on, zoom on;

%% Regolatore dinamico

Mf_star = Mf_min+5; % Margine di fase nominale desiderato tra 5 e 10
omega_c_star = omega_c_min*2.9;%=200 % %Pulsazione di attraversamento nominale nel range
omega_c_star_min=getGainCrossover(GG_e, 1);

% modulo e argomento in pulsazione scelta
mag_omega_c_star = abs(evalfr(GG_e,j*omega_c_star));
arg_omega_c_star = rad2deg(angle(evalfr(GG_e,j*omega_c_star)));

%vincoli rete 
phi_star = Mf_star - 180 - arg_omega_c_star;% 0 < phi_star < pi/2
phi_min  = Mf_min - 180 - arg_omega_c_star;

M_star = 1/mag_omega_c_star; % M_star > 1
M_star_min=1/omega_c_star_min;
M_star_min_2=1/cosd(phi_min);

phi_star_max = rad2deg(acos(1/M_star));
%vincoli reciproci per rete 

fprintf('M_star: %f\n\t(omega_c_star_min:%f -> M_star_min:%f)\n',M_star,omega_c_star_min,M_star_min);
fprintf('\t(Mf_star:%f -> phi_min:%f -> M_star_min_2:%f )\n',Mf_min,phi_min,M_star_min_2);

fprintf('phi_star: %f\n\t(phi_min:%f, phi_star_max: %f)\n',phi_star,phi_min,phi_star_max);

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

%Il polo ad alta frequenza R_high_frequency lo scelgo con una duplice consegna
%   1. Filtrare il rumore di misura ad alta frequenza, 
%   evitando che venga amplificato dall'azione derivativa della rete di anticipo
%   e inviato agli attuatori.
%   2. Rendere il regolatore strettamente proprio 
%   (numero di poli > numero di zeri), garantendone la realizzabilità fisica
%   e un'adeguata attenuazione alle frequenze molto elevate.

R_high_frequency = 1/(1 + s/4e3);
fprintf('R_high_frequency: %f\n',1/4e3);
RR_d = (1 + tau*s)/(1 + alpha * tau*s)*R_high_frequency;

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

margin(GG_e,{omega_plot_min,omega_plot_max});
grid on, zoom on;
% margine di fase
patch(Bnd_Mf_x, Bnd_Mf_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);

margin(LL,{omega_plot_min,omega_plot_max});