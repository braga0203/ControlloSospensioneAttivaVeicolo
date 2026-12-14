function [triple_valide] = tuning_rete(w_c_range, G_e, Mf_min, tipo_rete, rit_ag, N_ris,verbose)
%TUNING_RETE Individua le terne ammissibili [wc*; M*; phi*; n_reti]
%   Per tipo_rete == 'A' (Scenario B):
%     - usa n_reti = 1 dove basta una sola rete anticipatrice
%     - usa n_reti = 2 dove servono due reti anticipatrici identiche in cascata
%   Per tipo_rete == 'R' (Scenario A):
%     - usa n_reti = 1 per la rete ritardatrice

arguments (Input)
    w_c_range   (1,2) cell
    G_e
    Mf_min      (1,1) double
    tipo_rete   (1,1) char
    rit_ag      (1,1) double = 0
    N_ris       (1,1) double = 1000
    verbose     (1,1) double = 0
end

arguments (Output)
    triple_valide (4,:) double
end
    
    w_c_min = w_c_range{1};
    w_c_max = w_c_range{2};

    rit_marg_extra = 1e-6;
    wc_candidati   = logspace(log10(w_c_min), log10(w_c_max), N_ris); 

    if rit_ag == 0
        if upper(tipo_rete) == 'R'
            Mf_des = Mf_min + 5;
        else
            Mf_des = Mf_min + 10;
        end
    else
        Mf_des = Mf_min + rad2deg((rit_ag + rit_marg_extra) .* wc_candidati);
    end

    if verbose
        fprintf('\nMf_des target: min %.2f deg; max %.2f deg\n\n', min(Mf_des), max(Mf_des));
    end
    
    [mag, phase] = bode(G_e, wc_candidati);
    M_star       = 1 ./ squeeze(mag).';
    fase_Ge_deg  = squeeze(phase).';
    phi_star     = Mf_des - (180 + fase_Ge_deg);

    n_reti = zeros(1, N_ris); % 0 = non fattibile, 1 = 1 rete, 2 = 2 reti

    if upper(tipo_rete) == 'A'
        % Verifica 1 rete anticipatrice (con limite pratico 60° su phi*)
        ok_1 = (M_star > 1) & ...
               (phi_star > 0) & (phi_star <= 60) & ...
               (M_star .* cosd(phi_star) > 1);
        
        % Verifica 2 reti anticipatrici identiche (sqrt(M*), phi*/2)
        ok_2 = (M_star > 1) & ...
               (phi_star > 0) & (phi_star <= 120) & ...
               (sqrt(M_star) .* cosd(phi_star / 2) > 1);
        
        % Priorità a 1 rete; dove non va bene 1 rete ma va bene 2, assegna 2
        n_reti(ok_2) = 2;
        n_reti(ok_1) = 1;

    elseif upper(tipo_rete) == 'R'
        ok_rit = (M_star > 0) & (M_star < 1) & ...
                 (phi_star < 0) & (phi_star > -90) & ...
                 (cosd(phi_star) > M_star);
        
        n_reti(ok_rit) = 1;
    else
        error('tipo_rete "%c" non riconosciuto: usa ''A'' o ''R''.', tipo_rete);
    end

    % Filtra solo i punti con n_reti > 0
    ok = (n_reti > 0);
    valori = [wc_candidati; M_star; phi_star; n_reti];
    triple_valide = valori(:, ok);

    % Stampa riepilogo tabellare
    if verbose
        if isempty(triple_valide)
            fprintf('Nessuna soluzione valida trovata per rete "%c".\n', upper(tipo_rete));
        else
            n1 = sum(triple_valide(4, :) == 1);
            n2 = sum(triple_valide(4, :) == 2);
            fprintf('Trovate %d soluzioni valide per rete "%c" (%d con 1 rete, %d con 2 reti):\n', ...
                size(triple_valide, 2), upper(tipo_rete), n1, n2);
    
            idx = round(linspace(1, size(triple_valide, 2), min(15, size(triple_valide, 2))));
            T = array2table(triple_valide(:, idx).', ...
                'VariableNames', {'wc_rad_s', 'M_star', 'phi_star_deg', 'n_reti'});
            disp(T);
        end
    end
end