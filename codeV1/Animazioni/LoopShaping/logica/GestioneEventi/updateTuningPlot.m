function updateTuningPlot(fig,fig_scenario,tipo_rete)

    pnlPlots = findobj(fig_scenario, 'Title', 'Diagramma Bode');   
    regolatore = fig_scenario.UserData.regolatore;    
    
    GG_e_eq = regolatore.estesa;
    for k = 1:(regolatore.current - 1)
        if ~strcmp(regolatore.Reti(k).tipo, 'N')
            GG_e_eq = GG_e_eq * regolatore.Reti(k).tf;
        end
    end
    sld_wc              = findobj(fig, 'Tag', 'sld_wc');
    sld_mf              = findobj(fig, 'Tag', 'sld_mf');

    % Testi informativi e condizioni
    txt_wc_val          = findobj(fig, 'Tag', 'txt_wc_val');
    txt_mf_val          = findobj(fig, 'Tag', 'txt_mf_val');
    txt_m_star_val      = findobj(fig, 'Tag', 'txt_m_star_val');
    txt_phi_star_val    = findobj(fig, 'Tag', 'txt_phi_star_val');
    txt_Cond_guadagno   = findobj(fig, 'Tag', 'txt_Cond_guadagno');
    txt_Cond_sfasamento = findobj(fig, 'Tag', 'txt_Cond_sfasamento');
    txt_Cond_rete       = findobj(fig, 'Tag', 'txt_Cond_rete');

    % Bottoni
    btnInvia            = findobj(fig, 'Tag', 'btnInvia');
    btnAnnulla          = findobj(fig, 'Tag', 'btnAnnulla');

    % Assi e Oggetti Grafici Patch/Plot
    ax                  = findobj(fig, 'Type', 'axes');
    tuningPoint         = findobj(fig, 'Tag', 'tuningPoint');
    c_Guadagno          = findobj(fig, 'Tag', 'c_Guadagno');
    c_Sfasamento_1      = findobj(fig, 'Tag', 'c_Sfasamento_1');
    c_Sfasamento_2      = findobj(fig, 'Tag', 'c_Sfasamento_2');
    c_ALPHATAU          = findobj(fig, 'Tag', 'c_ALPHATAU');
    
    %utility
    m_star_max = 180;
    

    w_c = get(sld_wc, 'Value');
    M_f = get(sld_mf, 'Value');
    
    M_star = 1 / (abs(evalfr(GG_e_eq, 1i*w_c)));
    phi_star = M_f - 180 - rad2deg(angle(evalfr(GG_e_eq, 1i*w_c)));
    
    set(txt_wc_val, 'String', sprintf('%.2f rad/s', w_c));
    set(txt_mf_val, 'String', sprintf('%.1f°', M_f));
    
    set(txt_m_star_val, 'String', sprintf('%.2f', M_star));
    set(txt_phi_star_val, 'String', sprintf('%.1f°', phi_star));
    
    if tipo_rete == 'R'
        Cond_guadagno   = sprintf('0 < M* [%.2f] < 1', M_star);
        Cond_sfasamento = sprintf('-90° < phi* [%.1f°] < 0°', phi_star);
        Cond_rete       = sprintf('M* (%.2f) < cos(phi*) [%.2f]', M_star, cosd(phi_star));
    else
        Cond_guadagno   = sprintf('1 < M* [%.2f]', M_star);
        Cond_sfasamento = sprintf('0° < phi* [%.1f°] < 90°', phi_star);
        Cond_rete       = sprintf('1/M* [%.2f] < cos(phi*) [%.2f]', (1/M_star), cosd(phi_star));
    end
    
    rosso = [0.8 0 0];
    blue  = [0 0.4 0.8];
    if tipo_rete == 'R'
        if M_star < 0 || M_star > 1
            set(txt_Cond_guadagno, 'ForegroundColor', rosso);
        else
            set(txt_Cond_guadagno, 'ForegroundColor', blue);
        end
        if phi_star < -90 || phi_star > 0
            set(txt_Cond_sfasamento, 'ForegroundColor', rosso);
        else
            set(txt_Cond_sfasamento, 'ForegroundColor', blue);
        end
        if M_star > cosd(phi_star)
            set(txt_Cond_rete, 'ForegroundColor', rosso);
        else
            set(txt_Cond_rete, 'ForegroundColor', blue);
        end
    else
        if M_star < 1
            set(txt_Cond_guadagno, 'ForegroundColor', rosso);
        else
            set(txt_Cond_guadagno, 'ForegroundColor', blue);
        end
        if phi_star < 0 || phi_star > 90
            set(txt_Cond_sfasamento, 'ForegroundColor', rosso);
        else
            set(txt_Cond_sfasamento, 'ForegroundColor', blue);
        end
        if (M_star * cosd(phi_star)) < 1
            set(txt_Cond_rete, 'ForegroundColor', rosso);
        else
            set(txt_Cond_rete, 'ForegroundColor', blue);
        end
    end
    
    % Verifica se tutte le etichette hanno il ForegroundColor pari a blue
    if isequal(txt_Cond_guadagno.ForegroundColor, blue) && ...
        isequal(txt_Cond_sfasamento.ForegroundColor, blue) && ...
        isequal(txt_Cond_rete.ForegroundColor, blue)
    
        set(btnInvia, 'Enable', 'on');
    else
        set(btnInvia, 'Enable', 'off');
    end
    
    set(txt_Cond_guadagno, 'String', Cond_guadagno);
    set(txt_Cond_sfasamento, 'String', Cond_sfasamento);
    set(txt_Cond_rete, 'String', Cond_rete);
    
    set(tuningPoint, 'XData', M_star, 'YData', phi_star);
    
    if tipo_rete == 'R'
        xlim(ax, [0, 1.1]);
        ylim(ax, [-100, 10]);
    
        guadagno_X = [1, 1, m_star_max, m_star_max];
        guadagno_Y = [-180, 180, 180, -180];
    
        sfasamento_1_X = [0, 0, m_star_max, m_star_max];
        sfasamento_1_Y = [-180, -90, -90, -180];
    
        sfasamento_2_X = [0, 0, m_star_max, m_star_max];
        sfasamento_2_Y = [0, 180, 180, 0];
    
        phi_vec = linspace(-90, 0, 1000);
        M_lim = cosd(phi_vec);
    
        ALPHATAU_X = [M_lim, 1, 1];
        ALPHATAU_Y = [phi_vec, -90, -90];
    else
        xlim(ax, [0.9, 15]);
        ylim(ax, [-10, 100]);
    
        guadagno_X = [0, 0, 1, 1];
        guadagno_Y = [-180, 180, 180, -180];
    
        sfasamento_1_X = [0, 0, m_star_max, m_star_max];
        sfasamento_1_Y = [-180, 0, 0, -180];
    
        sfasamento_2_X = [0, 0, m_star_max, m_star_max];
        sfasamento_2_Y = [90, 180, 180, 90];
    
        phi_vec = linspace(0, 89.9, 1000);
        M_lim   = 1 ./ cosd(phi_vec);
    
        ALPHATAU_X = [1, M_lim, 1];
        ALPHATAU_Y = [0, phi_vec, 90];
    end
    
    set(c_Guadagno, 'XData', guadagno_X, 'YData', guadagno_Y);
    set(c_Sfasamento_1, 'XData', sfasamento_1_X, 'YData', sfasamento_1_Y);
    set(c_Sfasamento_2, 'XData', sfasamento_2_X, 'YData', sfasamento_2_Y);
    set(c_ALPHATAU, 'XData', ALPHATAU_X, 'YData', ALPHATAU_Y);
    
    drawnow limitrate;

    if tipo_rete == 'R'
        tf_rete = rete_ritardatrice(w_c,M_star,phi_star);
    else
        tf_rete = rete_anticipatrice(w_c,M_star,phi_star);
    end

    updatePannelloBode(fig_scenario,tf_rete);
end