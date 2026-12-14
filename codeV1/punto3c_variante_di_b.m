


%% PROGETTAZIONE del regolatore

addpath('C:\Users\braga\Documents\Matlab\Unibo\ControlliAutomatici\Autonomia_Esercitazioni\Controllo_sospensione_attiva_veicolo\codeV1\function');

%% 6. Regolatore dinamico

% Parametri ad hoc
regolatore_statico_fissato = 1;
Mf_agg = 5;
N_ris_tuning     = 10; % Risoluzione delle triple candidate

% Parametri per il filtro passa-basso ad alta frequenza
w_high_frequency = 4e3;
P_high_frequency = 1 / w_high_frequency;
R_high_frequency = 1 / (1 + s * P_high_frequency);

% Variabile di memoria tra Scenario B e Scenario A (Inf se non si passa da B)
w_c_ant_scelta = inf;

% Accumulatore regolatore dinamico complessivo 
RR_d_tot = tf(1);

% contatore iterazioni
i = 0;

% Mappatura specifiche 
Bnd_Mf  = {Bnd_Mf_x, Bnd_Mf_y}; % margine di fase: wc deve stare SOPRA
Bnd_d   = {Bnd_d_x,  Bnd_d_y};  % disturbi basse frequenze: L deve stare SOPRA
Bnd_Ta  = {Bnd_Ta_x, Bnd_Ta_y}; % assestamento: L deve stare SOPRA 0 dB
Bnd_n   = {Bnd_n_x,  Bnd_n_y};  % rumore alta frequenza: L deve stare SOTTO

% Individuo scenario iniziale
[ scenario_init, det_init] = individua_scenario(GG_e, Mf_agg, Bnd_Mf, Bnd_d, Bnd_Ta, Bnd_n);
fprintf('Scenario iniziale: %c\n', scenario_init);

% Preallocazione cell array per accumulare le righe del DB
records = {};
row_idx = 0;
t_start = tic;

if scenario_init == 'G'
    fprintf('Il sistema rispetta già tutte le specifiche (Scenario G).\n');

elseif scenario_init == 'A'
    % --- CASO SOLO SCENARIO A ---
    triple_A=tuning_rete({omega_c_min*1.1, omega_c_max}, GG_e, Mf_min+5, 'R', 0, N_ris_tuning);
    N_A = size(triple_A, 2);
    fprintf('Avvio grid search su %d candidate in Scenario A...\n', N_A);

    for idx_A = 1:N_A
        wc_A  = triple_A(1, idx_A);
        M_A   = triple_A(2, idx_A);
        phi_A = triple_A(3, idx_A);

        tf_rit = rete_ritardatrice(wc_A, M_A, phi_A);
        RR_d   = tf_rit * R_high_frequency;
        LL     = RR_d * GG_e;

        row_idx = row_idx + 1;
        records(row_idx, :) = valuta_combinazione(row_idx, 'A', ...
            NaN, NaN, NaN, NaN, 0, ...
            idx_A, wc_A, M_A, phi_A, ...
            LL, RR_d, Mf_agg, Bnd_Mf, Bnd_d, Bnd_Ta, Bnd_n);
    end

elseif scenario_init == 'B'
    % --- CASO SCENARIO B -> SCENARIO A ---
    w_min_ant = omega_c_min*1.2;
    w_max_ant = w_high_frequency / 3;

    triple_B=tuning_rete({w_min_ant, w_max_ant}, GG_e * R_high_frequency, Mf_min + 15, 'A', 0, N_ris_tuning);
    N_B = size(triple_B, 2);
    fprintf('Trovate %d candidate in Scenario B. Avvio esplorazione B -> A...\n', N_B);

    for idx_B = 1:N_B
        wc_B     = triple_B(1, idx_B);
        M_B      = triple_B(2, idx_B);
        phi_B    = triple_B(3, idx_B);
        n_reti_B = triple_B(4, idx_B);

        tf_ant = rete_anticipatrice(wc_B, M_B^(1/n_reti_B), phi_B/n_reti_B);
        RR_B   = (tf_ant^n_reti_B) * R_high_frequency;
        GG_e_B = RR_B * GG_e;

        [scen_dopo_B, ~]= individua_scenario(GG_e_B, Mf_agg, Bnd_Mf, Bnd_d, Bnd_Ta, Bnd_n);

        if scen_dopo_B == 'G'
            % Chiude già in G senza bisogno di rete ritardatrice
            row_idx = row_idx + 1;
            records(row_idx, :) = valuta_combinazione(row_idx, 'B->G', ...
                idx_B, wc_B, M_B, phi_B, n_reti_B, ...
                NaN, NaN, NaN, NaN, ...
                GG_e_B, RR_B, Mf_agg, Bnd_Mf, Bnd_d, Bnd_Ta, Bnd_n);

        elseif scen_dopo_B == 'A'
            w_max_rit = min(omega_c_max, wc_B);
            if w_max_rit > omega_c_min
                triple_A=tuning_rete({omega_c_min, w_max_rit}, GG_e_B, Mf_min+5, 'R', 0, N_ris_tuning);
                N_A = size(triple_A, 2);

                for idx_A = 1:N_A
                    wc_A  = triple_A(1, idx_A);
                    M_A   = triple_A(2, idx_A);
                    phi_A = triple_A(3, idx_A);

                    tf_rit = rete_ritardatrice(wc_A, M_A, phi_A);
                    RR_tot = tf_rit * RR_B;
                    LL     = tf_rit * GG_e_B;

                    row_idx = row_idx + 1;
                    records(row_idx, :) = valuta_combinazione(row_idx, 'B->A', ...
                        idx_B, wc_B, M_B, phi_B, n_reti_B, ...
                        idx_A, wc_A, M_A, phi_A, ...
                        LL, RR_tot, Mf_agg, Bnd_Mf, Bnd_d, Bnd_Ta, Bnd_n);
                end
            end
        end

        if mod(idx_B, 50) == 0 || idx_B == N_B
            fprintf('Progresso B: %d / %d (combinazioni valutate: %d | tempo: %.1f s)\n', ...
                idx_B, N_B, row_idx, toc(t_start));
        end
    end
end

% Costruzione tabella finale (DB)
col_names = { ...
    'ID', 'Percorso', 'Is_G', 'Scenario_Finale', ...
    'Ok_Crossover', 'Ok_Disturbi_BF', 'Ok_Assestamento', 'Ok_Rumore_HF', ...
    'Idx_B', 'wc_star_B', 'M_star_B', 'phi_star_B', 'n_reti_B', ...
    'Idx_A', 'wc_star_A', 'M_star_A', 'phi_star_A', ...
    'wc_finale', 'Mf_finale_deg', 'Gm_finale_dB', ...
    'Ta_5pct_s', 'Sovraelongazione_pct', 'Ordine_Regolatore'};

if isempty(records)
    warning('Nessuna combinazione generata.');
else
    DB_risultati = cell2table(records, 'VariableNames', col_names);

    % Salvataggio su file log CSV e file MAT
    timestamp = datestr(now, 'yyyymmdd_HHMMSS');
    %file_csv  = sprintf('log_db_regolatore_%s.csv', timestamp);
    %file_mat  = sprintf('log_db_regolatore_%s.mat', timestamp);
    file_csv  = 'log_db_regolatore.csv';
    file_mat  = 'log_db_regolatore.mat';

    writetable(DB_risultati, file_csv);
    save(file_mat, 'DB_risultati');

    n_valide = sum(DB_risultati.Is_G);
    fprintf('\n==========================================================\n');
    fprintf('Grid search completata in %.2f s.\n', toc(t_start));
    fprintf('Totale combinazioni testate : %d\n', height(DB_risultati));
    fprintf('Combinazioni valide (Is_G)  : %d (%.1f%%)\n', n_valide, 100 * n_valide / height(DB_risultati));
    fprintf('File salvati                : %s e %s\n', file_csv, file_mat);
    fprintf('==========================================================\n');
end

% --- Funzione locale di valutazione della singola combinazione ---
function riga = valuta_combinazione(id, percorso, idx_B, wc_B, M_B, phi_B, n_reti_B, ...
                                    idx_A, wc_A, M_A, phi_A, LL, RR_tot, Mf_agg, Bnd_Mf, Bnd_d, Bnd_Ta, Bnd_n)
    [ scen_fin, det]= individua_scenario(LL, Mf_agg, Bnd_Mf, Bnd_d, Bnd_Ta, Bnd_n);
    [Gm, Pm, ~, Wcp] = margin(LL);

    % Prestazioni ad anello chiuso (retroazione unitaria)
    T_cl = feedback(LL, 1);
    if isstable(T_cl)
        info = stepinfo(T_cl, 'SettlingTimeThreshold', 0.05);
        Ta5  = info.SettlingTime;
        Sov  = info.Overshoot;
    else
        Ta5  = NaN;
        Sov  = NaN;
    end

    riga = { ...
        id, percorso, (scen_fin == 'G'), scen_fin, ...
        det.ok_crossover, det.ok_d, det.ok_Ta, det.ok_n, ...
        idx_B, wc_B, M_B, phi_B, n_reti_B, ...
        idx_A, wc_A, M_A, phi_A, ...
        Wcp, Pm, 20*log10(Gm), ...
        Ta5, Sov, order(RR_tot)};
end


