function tuningRete(fig_scenario,pnlPlots,tipo_rete,specifiche)
    
    if(tipo_rete=='A')
        nome_rete ='RETE ANTICIPATRICE';
    else
        nome_rete = 'RETE RITARDANTE';
    end
    % --- CONFIGURAZIONE INIZIALE E FIGURA ---
    fig = figure('Name', ['Tuning ' nome_rete], ...
                 'NumberTitle', 'off', ...
                 'Units', 'normalized', ...
                 'Position', [0.1, 0.1, 0.8, 0.75]); % Posizione relativa sullo schermo
    
    % pannello grafica
    tuningGrafica(fig);

    % pannello controlli
    tuningGUI(fig,fig_scenario,tipo_rete,specifiche);
    
    % gestione eventi
    tuningEventHandler(fig,fig_scenario,tipo_rete,pnlPlots);

end