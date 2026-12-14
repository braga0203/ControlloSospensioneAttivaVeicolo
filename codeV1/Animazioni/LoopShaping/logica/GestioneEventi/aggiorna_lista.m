function aggiorna_lista(fig)
    % 1. Ricerca del controllo di testo nella figura
    lblReti = findobj(fig, 'Tag', 'lblRetiDisplay');
    if isempty(lblReti)
        return; % Previene errori se il controllo non esiste
    end

    % 2. Guard-rail su UserData per evitare crash di dot-indexing
    if ~isstruct(fig.UserData) || ~isfield(fig.UserData, 'regolatore')
        lblReti.String = sprintf('Reti Compensatrici (0/5):\nNessuna rete inserita');
        return;
    end

    regolatore = fig.UserData.regolatore;    

    % 3. Conteggio delle reti effettivamente attive
    current = regolatore.current - 1; 
    if current < 0, current = 0; end

    % 4. Caso 0 reti inserite
    if current == 0
        lblReti.String = sprintf('Reti Compensatrici (0/5):\nNessuna rete inserita');
        return;
    end

    % 5. Costruzione dinamica del Cell Array di righe
    righe = {};
    righe{1} = sprintf('Reti Compensatrici (%d/5):', current);

    for i = 1:5
        if ~strcmp(regolatore.Reti(i).tipo, 'N')
            righe{end+1} = sprintf('  Rete %d: Tipo %s', i, regolatore.Reti(i).tipo); %#ok<AGROW>
        end
    end

    % 6. Assegnazione al controllo di testo multilinea
    lblReti.String = righe;
end