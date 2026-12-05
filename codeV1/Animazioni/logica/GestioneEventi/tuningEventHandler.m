function tuningEventHandler(fig,tipo_rete,GG_e,pnlPlots)
    
    sld_wc = findobj(fig, 'Tag', 'sld_wc');
    sld_mf = findobj(fig, 'Tag', 'sld_mf');

    % --- RIGENERAZIONE GRAFICO CONTINUA (LISTENERS) ---
    addlistener(sld_wc, 'ContinuousValueChange', @(src,evetn)updateTuningPlot(fig,tipo_rete,GG_e,pnlPlots));
    addlistener(sld_mf, 'ContinuousValueChange', @(src,evetn)updateTuningPlot(fig,tipo_rete,GG_e,pnlPlots));

    % Primo tracciamento al caricamento
    updateTuningPlot(fig,tipo_rete,GG_e,pnlPlots);
end