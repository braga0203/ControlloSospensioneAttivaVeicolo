function updatePannelloBode(fig,tf_rete)
    %R_1 = regolatore.RR_d_1;
    %R_2 = regolatore.RR_d_2;
    %R_3 = regolatore.RR_d_3;
    %R_4 = regolatore.RR_d_4;
    %R_5 = regolatore.RR_d_5;
    % 
    pnlPlots = findobj(fig, 'Title', 'Diagramma Bode');
    regolatore = fig.UserData.regolatore;    
    
    GG_e_eq = regolatore.estesa;
    for k = 1:(regolatore.current - 1)
        if ~strcmp(regolatore.Reti(k).tipo, 'N')
            GG_e_eq = GG_e_eq * regolatore.Reti(k).tf;
        end
    end
    L=GG_e_eq*tf_rete;
    
    [L_magnitude,L_phase,L_w] = bode(L,{1e-4,1e4});
    
    L_mag_vec = squeeze(L_magnitude);
    L_phase_vec = squeeze(L_phase);
    L_omega_range = L_w;
    
    L_guadagno_Y = 20 * log10(L_mag_vec);  % Magnitude in dB
    L_fase_Y     = unwrap(L_phase_vec * (pi/180)) * (180/pi);
    L_guadagno_X = L_omega_range;

    L_Modulo = findobj(pnlPlots,  'Tag','L_Modulo');
    L_Fase = findobj(pnlPlots,  'Tag','L_Fase');

    % Aggiorna i dati della funzione di anello candidata
    set(L_Modulo, 'XData', L_guadagno_X, 'YData', L_guadagno_Y);
    set(L_Fase, 'XData', L_guadagno_X, 'YData', L_fase_Y);
end