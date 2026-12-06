function aggiungi_rete(fig, fig2, tipo_rete)
    regolatore = fig2.UserData.regolatore;  
    sld_wc = findobj(fig, 'Tag', 'sld_wc');
    sld_mf = findobj(fig, 'Tag', 'sld_mf');

    w_c = get(sld_wc, 'Value');
    M_f = get(sld_mf, 'Value');
    
    % Calcolo Ge_eq con le sole reti precedenti a quella in creazione
    GG_e_eq = regolatore.estesa;
    for k = 1:(regolatore.current - 1)
        if ~strcmp(regolatore.Reti(k).tipo, 'N')
            GG_e_eq = GG_e_eq * regolatore.Reti(k).tf;
        end
    end

    % Valutazione parametri su GG_e_eq
    val_freq = evalfr(GG_e_eq, 1i * w_c);
    M_star   = 1 / abs(val_freq);
    phi_star = M_f - 180 - rad2deg(angle(val_freq));
    
    current = regolatore.current;
    if tipo_rete == 'R'
        tf_rete = rete_ritardatrice(w_c, M_star, phi_star);
    else
        tf_rete = rete_anticipatrice(w_c, M_star, phi_star);
    end

    % Assegnazione permanente nel regolatore
    regolatore.Reti(current).tf   = tf_rete;
    regolatore.Reti(current).tipo = tipo_rete;
    regolatore.current            = current + 1;

    % Persistenza in UserData
    fig2.UserData.regolatore = regolatore;

    pnlPlots = findobj(fig2, 'Tag', 'pnlPlots');
    if isempty(pnlPlots)
        pnlPlots = findobj(fig2, 'Title', 'Diagramma Bode');
    end
    
    delete(fig); 
    
    aggiorna_lista(fig2);
    updatePannelloBode(pnlPlots, fig2,tf_rete);
end