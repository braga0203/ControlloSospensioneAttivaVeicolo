
%% Specifiche
% NB:   Le specifiche temporali si riferiscono alla risposta al gradino
%       in assenza di disturbi e con condizioni iniziali nulle 
%       del modello incrementale.
%
% Specifiche temporali:     sovraelongazione e tempo di assestamento
% Specifiche statiche:      errore a regime
% Specifiche frequenziali:  margine di fase e attenuazione in decibel

%% 1. Errore a regime

%   segnale
%   w(t) = W * 1(t)     con     |W| <= 5e^-3 m
WW_star = 5*1e-3;

%   disturbo di uscita
%   d(t) = D * 1(t)     con     |D| <= 5e^-3 m
DD_star = 5*1e-3;

%   errore a regime
e_star = 0.1;   %SCENARIO A
e_star_1 = 0;    %SCENARIO B ->> se gradino un polo nell'origine 
% guardo con pole(G) se ci sono poli dell'origine nel caso non ci sia 
% si inserisce un polo nel regolatore statico

%% 2. Sovraelongazione e Tempo di assestamento

% Sovraelongazione massima e tempo d'assestamento all'5%
S_star = 20;
T_star = 0.28;

%% 3. Margine di fase

% Margine di fase
Mf_star_esp = 60;

%% 4. attenuazione disturbo sull'uscita
A_d = 10;
omega_d_min = omega_plot_min;        % = 0; impossibile su scala logaritmica 
omega_d_MAX = 0.8;

%% 5. attenuazione disturbo di misura
A_n = 30;
omega_n_min = 5*1e2;
omega_n_MAX = 2*1e3;

%% Mappatura Specifiche 

%% 1. Mappatura: Errore a regime non nullo (statica)
%       Valore minimo prescritto per L(0)
%       Questo termine determina il guadagno statico minimo necessario
%       per contenere l'errore a regime entro la soglia tollerata e_star.

mu_s_error = (DD_star+WW_star)/e_star;

% W(S) e D(S) essendo trasformate di gradini hanno un solo polo ( K = 1 )
% quindi in L(s) ci saranno (k - 1 = 0) poli

%% 2. Mappatura: Margine di fase, Sovraelongazione e tempo di assestamento (dinamica)

% Ipotesi di progettazione: Progettiamo la funzione ad anello L(j*omega) in
% modo tale che la funzione di sensibilità complementare F(j*omega)
% si approssimabile a un sistema del 2° ordine standard, quindi con
% una coppia di poli complessi e coniugati dominanti in una pulsazione
% normale circa uguale alla pulsazione critica (pulsazione in cui la 
% funzione ad anello attraversa gli O dB)

% Motivazione scelta progettuale:
% 1. Un sistema reale a ciclo chiuso F(s) può avere molti poli e zeri, ma 
%    questa approssimazione di F(s) ci permette di usare le formule
%    analitiche di mappature viste a lezione. In particolare quella che
%    lega la sovralelongazione percentuale unicamente al coefficiente di
%    smorzamento e quella che lega il tempo di assestamento al prodotto tra
%    la tensione natura e il coefficiente di smorzamento.
% 2. Si pone la pulsazione naturale circa uguale alla pulsazione critica,
%    in cui L(s) è unitaria e F(s) ha un picco di risonanza per meglio
%    aprossimare i sistemi standard di 2° ordine

% Uso delle formule analitiche
% Calcolo specifiche S% => xi_Star => Margine di fase

% Calcolo del coefficiente minimo di smorzamento dalla sovraelongazione prescritta
xi_star = abs(log(S_star/100))/sqrt(pi^2 + log(S_star/100)^2);

% Calcolo margine di fase minimo 
% indicato dal termine che da più rubustezza tra quello prescritto
% da specifica e quello prescritto dalla sovraelongazione prescritta
Mf_min  = max(xi_star*100,Mf_star_esp);

% Ricapitolando
% Il margine di fase minimo indica la distanza che la prescrizione di robustezza
% detta rispetto alla alla condizione di instabilità -180°.
% 
% La stabilità a ciclo chiuso dipende dall'interferenza del segnale nel nodo di retroazione.
%
% Quando la funzione d'anello aggiunge uno sfasamento di -180°,
% la retroazione negativa inverte nuovamente il segno del segnale,
% trasformandosi di fatto in una retroazione positiva con un ritardo totale
% di -360° che riporta l'errore in perfetta fase con l'ingresso.
% 
% In questa condizione, il comportamento del sistema è regolato unicamente 
% dal guadagno d'anello a quella frequenza: 
%   1. Guadagno superiore a 1 ( mu > 0dB ): 
%       Il segnale si amplifica a ogni giro d'anello, innescando 
%       un'oscillazione di ampiezza crescente che rende il sistema instabile.
%   2. Guadagno pari a 1 ( mu = 0 dB): 
%       Il segnale si riproduce identico a ogni ciclo, 
%       mantenendo un'oscillazione permanente al limite della stabilità.
%   3. Guadagno inferiore a 1 ( mu < 0dB ): 
%       Il segnale si attenua progressivamente a ogni passaggio, 
%       smorzando l'oscillazione e garantendo la stabilità.
% 
% Per questo motivo, la stabilità robusta richiede che il modulo
% della funzione d'anello scenda sotto lo 0 dB prima che la fase raggiunga
% i -180°, garantendo un margine di fase positivo alla frequenza di taglio.

% Il margine di fase e le specifiche prestazionali indicano una banda o finestra 
% di lavoro per la pulsazione critica omega_c della funzione ad anello L(s). 
% In particolare:
%
% 1. Il limite inferiore (spinta dalla bassa frequenza - omega_c deve essere ABBASTANZA ALTA):
%    1.1 Deve essere ABBASTANZA ALTA da rispettare la risposta veloce del sistema
%        (garantendo un tempo di assestamento Ta suff. piccolo: Mf * omega_c >= 460/Ta).
%    1.2 Deve essere ABBASTANZA ALTA da garantire un alto guadagno |L(jw)| >> 1
%        nella banda dei disturbi sull'uscita d(t) a bassa frequenza.
%
% 2. Il limite superiore (freno dall'alta frequenza - omega_c deve essere ABBASTANZA BASSA):
%    2.1 Deve essere ABBASTANZA BASSA da garantire un basso guadagno |L(jw)| << 1
%        nella banda in cui si richiede l'attenuazione del rumore di misura n(t).
%    2.2 Deve essere ABBASTANZA BASSA da evitare che i ritardi di fase ad alta 
%        frequenza (ritardi puri e dinamiche non modellate) facciano crollare 
%        la fase sotto i -180°, erodendo il margine di fase Mf e 
%        destabilizzando il sistema (polo aggiuntivo rete ritardatrice).
%

% Spinta dalla bassa frequenza o specifica di assestamento 

omega_Ta_min = omega_plot_min;      % lower bound per il plot
omega_Ta_max = 172/(Mf_min*T_star); % omega_c >= 460/(Mf*T^*) ~ 4.6 =  omega_c_min

% Specifiche su tempo di assestamento mappate
% Regione proibita per |L(s)| per specifica tempo di assestamento
Bnd_Ta_x = [omega_Ta_min; omega_Ta_max; omega_Ta_max; omega_Ta_min];
Bnd_Ta_y = [0; 0; -150; -150];

omega_c_min = omega_Ta_max;         % Abbastanza alta da garantire robustezza 
omega_c_max = omega_n_min;          % Inizia banda attenuazione disturbi di misura

phi_up = Mf_min - 180;
phi_low = -270;                     % lower bound per il plot

% Specifiche su sovraelongazione e margine di fase minime mappate
% Regione proibita per arg(L(j*omega_c)) per specifica tempo di
% assestamento e margine di fase
Bnd_Mf_x = [omega_c_min; omega_c_max; omega_c_max; omega_c_min];
Bnd_Mf_y = [phi_up; phi_up; phi_low; phi_low];

%NB: quest'ultima fase è proibita solo per la pulsazione critica


%% 3. Mappatura: Attenuazione disturbi in uscita 

%       Specifiche su d distrurbo uscita quindi basse frequenze
%       Devo stare abbastanza alto di un certo A_d per la mia L(s) 
%       nella data banda in basse frequenze
Bnd_d_x = [omega_d_min; omega_d_MAX; omega_d_MAX; omega_d_min];
Bnd_d_y = [A_d; A_d; -150; -150];

% Ricapitolando
% Per attenuare un disturbo in uscita a basse frequenze, 
% il sistema a ciclo chiuso sfrutta l'approssimazionedi L(s) 
% alla funzione di sensibilità S(s),
% che descrive la trasmissione dal disturbo all'uscita.

% Garantendo un alto guadagno d'anello ( |L(j*omega)| >> 1 ) 
% nella banda d'interesse, la sensibilità si approssima 
% all'inverso del guadagno stesso (|S(s)| circa 1/|L(j*omega)| << 1 ), 
% schiacciando l'effetto del disturbo sull'uscita. 

% Dal punto di vista fisico, un alto guadagno rende la retroazione 
% estremamente reattiva: anche una minima deviazione generata dal disturbo
% produce un'azione di controllo forte e
% immediata che la cancella prima che impatti la risposta.

%% 4. Mappatura: Attenuazione disturbi di misura

%       Specifiche su n distrurbo misura quindi alte frequenze
%       Devo stare abbastanza basso sotto un certo A_n per la mia L(s)
%       nella data banda in alte frequenze

Bnd_n_x = [omega_n_min; omega_n_MAX; omega_n_MAX; omega_n_min];
Bnd_n_y = [-A_n; -A_n; 100; 100];

% Ricapitolando 
% Per attenuare il rumore di misura ad alte frequenze, 
% il sistema a ciclo chiuso sfrutta l'approssimazionedi L(s) 
% alla funzione di sensibilità complementare F(s),
% che descrive la trasmissione dal disturbo di misura.

% Garantendo un basso guadagno d'anello ( |L(j*omega)| << 1 ) 
% nella banda di interesse, la sensibilità complementare si approssima 
% al guadagno stesso ( |F(j*omega)| circa |L(j*omega)| << 1),
% bloccando il passaggio del rumore verso l'uscita. 

% Dal punto di vista fisico, abbassare il guadagno ad alte frequenze "acceca"
% la retroazione rispetto alle oscillazioni veloci e spurie del sensore:
% il controllore le ignora anziché amplificarle ed iniettarle nell'azione di comando.

%% Effetto mappatura specifiche:
% Grafico Bode utile come riferimento per il loopshaping di L(s) 

figure(2);

hold on;
% attenuazione rumore uscita
patch(Bnd_d_x, Bnd_d_y,'r','FaceAlpha',0.2,'EdgeAlpha',0); 
% attenuazione rumore misura
patch(Bnd_n_x, Bnd_n_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);
% tempo di assestamento ??
patch(Bnd_Ta_x, Bnd_Ta_y,'b','FaceAlpha',0.2,'EdgeAlpha',0);
margin(GG,{omega_plot_min,omega_plot_max});
% margine di fase
patch(Bnd_Mf_x, Bnd_Mf_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);
grid on, zoom on;