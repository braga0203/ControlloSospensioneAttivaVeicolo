function modifica_RD(src,evt,pnlControls,pnlPlots,specifiche)
    % valori bottoni
    if  src.Value==0
        tipo_rete='A';
    else 
        tipo_rete='R';
    end
    versione = src.String;
    
    % elementi grafici modificati
    lblReti = findobj(pnlControls, 'Tag', 'lblRetiDisplay');
    if(versione=='+')

        reti = lblReti.UserData; % Extract existing cell array

        % Check upper limit (Max 5 elements)
        if numel(reti) >= 5
            msgbox('Limite massimo di 5 reti compensatrici raggiunto!', 'Attenzione', 'warn');
            return;
        end
        tuningRete(pnlPlots,tipo_rete,specifiche);

        % Add new network element (struct or string)
        idx = numel(reti) + 1;
        nuova_Rete.stampa = sprintf('Rete %d: Tipo %s', idx, tipo_rete);
        nuova_Rete.tipo = tipo_rete;
        reti{end+1} = nuova_Rete;

        % Store updated data back into UserData and update display text
        lblReti.UserData = reti;
        %updateLabelDisplay();
    end
    if(versione=='-')
        reti = lblReti.UserData;
        value = src.Value;
        if value==1
            tipo_cercato='R';
        else
            tipo_cercato='A';
        end

        % Check lower limit
        if isempty(reti)
            return;
        end
    
        % Trova gli indici di tutte le reti che corrispondono a tipo_cercato
        idx_match = find(arrayfun(@(x) strcmp(x{1}.tipo, tipo_cercato), reti));
        
        if ~isempty(idx_match)
            target_idx = idx_match(end); % Prende l'ultimo indice trovato
            reti(target_idx) = [];   % Rimuove l'elemento

            % Aggiorna UserData e ridisegna la label
            lblReti.UserData = reti;
            %updateLabelDisplay();
        else
            fprintf('Nessuna rete di tipo %s da rimuovere.\n', tipo_cercato);
        end
        % Store updated data back into UserData and update display text
        lblReti.UserData = reti;
        updateLabelDisplay();
    end
end