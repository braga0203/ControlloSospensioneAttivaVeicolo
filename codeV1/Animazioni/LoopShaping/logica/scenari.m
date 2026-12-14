

function scenari(patches,specifiche,regolatore,infoBode)  

    % Figura
    fig = figure('Name', 'Loop Shaping', ...
        'Position', [200, 100, 1000, 600]); % [left, bottom, width, height]
    fig.UserData = struct();
    fig.UserData.regolatore = regolatore;
    %% 1. Grafica Pannello diagramma di Bode
    scenariGrafici(fig,patches,infoBode);

    %% 2. Grafica Pannello GUI
    scenariGUI(fig,regolatore);
    
    %% 3. Logica
    scenariEventHandler(fig,specifiche);
    
    % Limita il refresh grafico a un massimo di 20 FPS per non bloccare l'interfaccia
    drawnow limitrate;

end
