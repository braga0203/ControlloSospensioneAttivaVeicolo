function [scenario, dettagli] = individua_scenario(G_e, Mf_agg, Bnd_Mf, Bnd_d, Bnd_Ta, Bnd_n, N_punti,verbose)
%INDIVIDUA_SCENARIO Individua lo scenario di progetto ('G', 'A', 'B')
%   Estrae [w_min, w_max] e Mf_base dal poligono Bnd_Mf = {Bnd_Mf_x, Bnd_Mf_y},
%   applica il margine extra Mf_agg e verifica le aree proibite Bnd_d, Bnd_Ta, Bnd_n.

arguments (Input)
    G_e
    Mf_agg     (1,1) double
    Bnd_Mf     cell = {}
    Bnd_d      cell = {}
    Bnd_Ta     cell = {}
    Bnd_n      cell = {}
    N_punti    (1,1) double = 2000
    verbose     (1,1) double = 0
end

arguments (Output)
    scenario   (1,1) char
    dettagli   struct
end

% 1. Estrazione banda [w_min, w_max] e Mf_min da Bnd_Mf 

w_min   = min(Bnd_Mf{1});
w_max   = max(Bnd_Mf{1});
fase_min_ammessa = max(Bnd_Mf{2});  % Bordo superiore del rettangolo verde (es. -115 deg)
Mf_base = 180 + fase_min_ammessa;   % Margine di fase base da specifica
Mf_min  = Mf_base + Mf_agg;         % Margine di fase target comprensivo di Mf_agg

if w_min <= 0 || w_max <= w_min
    error('Intervallo non valido ricavato da Bnd_Mf: assicurati che 0 < w_min < w_max.');
end

% 2. Verifica preliminare attraversamento a 0 dB e margine di fase
[Gm, Pm_attuale, ~, Wcp_attuale] = margin(G_e);
all_wc = getGainCrossover(G_e, 1);

ok_crossover = ~isempty(all_wc) && isscalar(all_wc) && ...
               (Wcp_attuale >= w_min) && (Wcp_attuale <= w_max) && ...
               (Pm_attuale > Mf_min) && (Gm > 1);

% 3. Verifica rispetto delle aree proibite sui moduli
%ok_d  = verifica_area(G_e, Bnd_d,  'sopra', 200); % Modulo >= bordo superiore Bnd_d
%ok_Ta = verifica_area(G_e, Bnd_Ta, 'sopra', 200); % Modulo >= bordo superiore Bnd_Ta (0 dB)
%ok_n  = verifica_area(G_e, Bnd_n,  'sotto', 300); % Modulo <= bordo inferiore Bnd_n (es. -30 dB)
% In individua_scenario.m:
ok_d  = verifica_area(G_e, Bnd_d,  'sopra', 200, 0.25); % Tolleranza 0.25 dB per la coda della ritardatrice
ok_Ta = verifica_area(G_e, Bnd_Ta, 'sopra', 200, 1e-3);
ok_n  = verifica_area(G_e, Bnd_n,  'sotto', 300, 1e-3);

ok_aree = ok_d && ok_Ta && ok_n;

% 4. Analisi della fase su tutta la banda [w_min, w_max]
w_c_range = logspace(log10(w_min), log10(w_max), N_punti);
[~, phase] = bode(G_e, w_c_range);
Mf_attuale = 180 + phase(:)';
condizione_fase = Mf_attuale > Mf_min;

% 5. Assegnazione dello scenario
if ok_crossover && ok_aree
    scenario = 'G';
elseif any(condizione_fase)
    scenario = 'A';
else
    scenario = 'B';
end

% Salvo stato e parametri ricavati in dettagli
dettagli.w_min        = w_min;
dettagli.w_max        = w_max;
dettagli.Mf_base      = Mf_base;
dettagli.Mf_agg       = Mf_agg;
dettagli.Mf_target    = Mf_min;
dettagli.ok_crossover = ok_crossover;
dettagli.ok_d         = ok_d;
dettagli.ok_Ta        = ok_Ta;
dettagli.ok_n         = ok_n;
dettagli.Wcp          = Wcp_attuale;
dettagli.Pm           = Pm_attuale;

% 6. Stampa report omogeneizzata
if verbose
    fprintf('==========================================================\n');
    fprintf('==============[ Analisi Banda e Scenario ]================\n');
    fprintf('==========================================================\n');
    fprintf('Banda di progetto [w_min, w_max] : [%.4f, %.4f] rad/s\n', w_min, w_max);
    fprintf('Margine di fase (base + agg)     : %.2f + %.2f = %.2f deg\n', Mf_base, Mf_agg, Mf_min);
    
    if ~isnan(Wcp_attuale) && ~isinf(Wcp_attuale)
        fprintf('Pulsazione di taglio attuale     : %.4f rad/s (Mf = %.2f deg)\n', Wcp_attuale, Pm_attuale);
    else
        fprintf('Pulsazione di taglio attuale     : Nessun attraversamento a 0 dB\n');
    end
    
    fprintf('----------------------------------------------------------\n');
    fprintf('Specifica disturbi BF (Bnd_d)    : %s\n', bool2str(ok_d));
    fprintf('Specifica assestamento (Bnd_Ta)  : %s\n', bool2str(ok_Ta));
    fprintf('Specifica rumore HF (Bnd_n)      : %s\n', bool2str(ok_n));
    fprintf('----------------------------------------------------------\n');
    
    stato_corrente = condizione_fase(1);
    inizio_intervallo = w_c_range(1);
    for k = 2:length(w_c_range)
        if condizione_fase(k) ~= stato_corrente
            stampa_intervallo(inizio_intervallo, w_c_range(k-1), stato_corrente, Mf_min);
            stato_corrente = condizione_fase(k);
            inizio_intervallo = w_c_range(k);
        end
    end
    stampa_intervallo(inizio_intervallo, w_c_range(end), stato_corrente, Mf_min);
    
    fprintf('==========================================================\n');
    fprintf('Risultato finale                 : Scenario %c\n', scenario);
    fprintf('==========================================================\n\n');
end
end

% --- Funzioni ausiliarie locali ---
function is_valid = verifica_area(G_e, Bnd, verso, n_pts, toll_dB)
    if nargin < 5, toll_dB = 1e-3; end
    if isempty(Bnd) || numel(Bnd) < 2 || isempty(Bnd{1}) || isempty(Bnd{2})
        is_valid = true;
        return;
    end
    w_start = max(min(Bnd{1}), 1e-4);
    w_end   = max(Bnd{1});
    if w_end <= w_start
        is_valid = true;
        return;
    end

    w_grid = logspace(log10(w_start), log10(w_end), n_pts);
    mag_dB = 20 * log10(squeeze(bode(G_e, w_grid)));

    if strcmpi(verso, 'sopra')
        is_valid = all(mag_dB >= (max(Bnd{2}) - toll_dB));
    else
        is_valid = all(mag_dB <= (min(Bnd{2}) + toll_dB));
    end
end


function txt = bool2str(flag)
    if flag
        txt = 'RISPETTATA (OK)';
    else
        txt = 'VIOLATA (Area proibita attraversata)';
    end
end

function stampa_intervallo(w_start, w_end, is_superiore, Mf_min)
    if is_superiore
        fprintf('Mf >  %5.1f deg                  : w_c in [%.4f, %.4f] rad/s\n', Mf_min, w_start, w_end);
    else
        fprintf('Mf <= %5.1f deg                  : w_c in [%.4f, %.4f] rad/s\n', Mf_min, w_start, w_end);
    end
end