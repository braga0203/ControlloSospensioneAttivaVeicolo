function modifica_RD(src, evt,fig, specifiche)
    regolatore = fig.UserData.regolatore;    

    pnlControls = findobj(fig, 'Title', 'Pannello di Controllo');
    % Valori bottoni
    if src.Value == 0
        tipo_rete = 'A';
    else 
        tipo_rete = 'R';
    end
    versione = src.String;
    
    % Elementi grafici modificati
    lblReti = findobj(pnlControls, 'Tag', 'lblRetiDisplay');

    % Ramo AGGIUNTA (+)
    if strcmp(versione, '+')
        % Verifica limite massimo di 5 reti direttamente su regolatore.current
        if regolatore.current > 5
            msgbox('Limite massimo di 5 reti compensatrici raggiunto!', 'Attenzione', 'warn');
            return;
        end

        % Apre la finestra di tuning passando fig come riferimento principale
        tuningRete(fig,tipo_rete, specifiche);
    end

    if strcmp(versione, '-')
        % Determina il tipo di rete da rimuovere in base al valore del pulsante
        if src.Value == 1
            tipo_cercato = 'R'; % Lag
        else
            tipo_cercato = 'A'; % Lead
        end
        
        % 1. Cerca l'ultimo indice in regolatore.Reti corrispondente a tipo_cercato
        idx_match = [];
        for i = 1:numel(regolatore.Reti)
            if strcmp(regolatore.Reti(i).tipo, tipo_cercato)
                idx_match = i; % Mantiene l'ultimo indice trovato
            end
        end

        % 2. Se è stata trovata una rete del tipo richiesto, la rimuove
        if ~isempty(idx_match)
            % Ripristina la funzione di trasferimento unitaria e il tipo inattivo 'N'
            regolatore.Reti(idx_match).tf   = tf(1);
            regolatore.Reti(idx_match).tipo = 'N';

            % Compattazione/Riorganizzazione dell'array per non lasciare "buchi"
            % Shift a sinistra di tutti gli elementi successivi a idx_match
            for k = idx_match:(numel(regolatore.Reti) - 1)
                regolatore.Reti(k) = regolatore.Reti(k+1);
            end
            % Resetta l'ultimo elemento ripristinandolo inattivo
            regolatore.Reti(end).tf   = tf(1);
            regolatore.Reti(end).tipo = 'N';

            % Decrementa il puntatore alle reti attive
            if regolatore.current > 1
                regolatore.current = regolatore.current - 1;
            end

            % Sincronizza anche UserData di lblReti se utilizzato
            if iscell(lblReti.UserData) && ~isempty(lblReti.UserData)
                % Rimuove l'ultimo elemento dalla cell array UserData
                lblReti.UserData(end) = [];
            end
            fig.UserData.regolatore = regolatore;
            % 3. Aggiorna l'interfaccia grafica e i diagrammi di Bode
            aggiorna_lista(fig);
            updatePannelloBode(fig,tf(1));
        else
            msgbox(sprintf('Nessuna Rete di Tipo %s da rimuovere!', tipo_cercato), ...
                   'Info', 'help');
        end
    end
end