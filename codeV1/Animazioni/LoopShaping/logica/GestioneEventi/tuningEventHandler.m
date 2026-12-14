function tuningEventHandler(fig,fig_scenario,tipo_rete)
    
    % slider
    sld_wc = findobj(fig, 'Tag', 'sld_wc');
    sld_mf = findobj(fig, 'Tag', 'sld_mf');
    
    % bottoni

    invia = findobj(fig, 'Tag', 'btnInvia');
    annulla = findobj(fig, 'Tag', 'btnAnnulla');


    % --- RIGENERAZIONE GRAFICO CONTINUA (LISTENERS) ---
    addlistener(sld_wc, 'ContinuousValueChange', ...
        @(src,evetn)updateTuningPlot(fig,fig_scenario,tipo_rete));
    addlistener(sld_mf, 'ContinuousValueChange', ...
        @(src,evetn)updateTuningPlot(fig,fig_scenario,tipo_rete));

    set(annulla, 'Callback', @(src,evt) anulla_aggiunta(fig,fig_scenario));
    set(invia, 'Callback', @(src,evt)aggiungi_rete(fig,fig_scenario,tipo_rete));
    % Primo tracciamento al caricamento
    updateTuningPlot(fig,fig_scenario,tipo_rete);
end