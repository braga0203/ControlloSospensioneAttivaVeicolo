function scenariEventHandler(fig,specifiche)

    % Trova i pannelli
    pnlPlots = findobj(fig, 'Title', 'Diagramma Bode');
    pnlCntrl = findobj(fig, 'Title', 'Pannello di Controllo');

    %Gestione eventi Pannello di Controllo
    bottoni = findobj(pnlCntrl, 'Style', 'pushbutton');
    set(bottoni, 'Callback', ...
        @(src,evt)modifica_RD(src,evt,fig,pnlCntrl,pnlPlots,specifiche));
    
end