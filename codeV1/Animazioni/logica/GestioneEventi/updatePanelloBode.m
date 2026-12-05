function updatePanelloBode(pnlPlots)
    R_1 = regolatore.RR_d_1;
    R_2 = regolatore.RR_d_2;
    R_3 = regolatore.RR_d_3;
    R_4 = regolatore.RR_d_4;
    R_5 = regolatore.RR_d_5;
    
    L=GG_e*R_1*R_2*R_3*R_4*R_5;
    
    [L_magnitude,L_phase,L_w] = bode(L,{omega_plot_min,omega_plot_max});
    
    L_mag_vec = squeeze(L_magnitude);
    L_phase_vec = squeeze(L_phase);
    L_omega_range = L_w;
    
    L_guadagno_Y = 20 * log10(L_mag_vec);  % Magnitude in dB
    L_fase_Y     = unwrap(L_phase_vec * (pi/180)) * (180/pi);
    L_guadagno_X = L_omega_range;

    L_Modulo = findobj(pnlPlots, 'Style', 'pushbutton', 'String', 'Invia');
    L_Fase = findobj(pnlPlots, 'Style', 'pushbutton', 'String', 'Invia');

    % Aggiorna i dati della funzione di anello candidata
    set(L_Modulo, 'XData', L_guadagno_X, 'YData', L_guadagno_Y);
    set(L_Fase, 'XData', L_guadagno_X, 'YData', L_fase_Y);
end