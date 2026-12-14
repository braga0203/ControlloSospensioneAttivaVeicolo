

function scenariGrefici(fig,patches,infoBode)
    pnlPlots = uipanel('Parent', fig, ...
        'Title', 'Diagramma Bode','Tag', 'pnlPlots', ...
        'Position', [0.01, 0.01, 0.73, 0.98]); % Unità relative [X, Y, W, H]
   
    ax1 = subplot(2,1,1,'Parent', pnlPlots);
    ax2 = subplot(2,1,2,'Parent', pnlPlots);
   
    % zoom
    ylim(ax2, [-200, 20]);
    xlim(ax2, [1e-4, 1e4]);
    xlim(ax1, [1e-4, 1e4]);
    ylim(ax1, [-100, 20]);

    % Grafico Bode modello esteso
    
    mag_vec = squeeze(infoBode.magnitude);
    phase_vec = squeeze(infoBode.phase);
    omega_range = infoBode.w;

    guadagno_Y = 20 * log10(mag_vec);  % Magnitude in dB
    fase_Y     = unwrap(phase_vec * (pi/180)) * (180/pi);
    guadagno_X = omega_range;

     % 1.1 Grafico Modulo
    G_Modulo = semilogx(ax1,guadagno_X,guadagno_Y,'b-', 'LineWidth',1);
    grid(ax1, 'on');
    title(ax1, 'Magnitude Response');
    ylabel(ax1, 'Magnitude [dB]');
    xlabel(ax1, 'Frequency [rad/s]');
    
    % patches 
    patch_Rumore_Uscita = patch(ax1, patches.d.XData, patches.d.YData,'r', ...
        'FaceAlpha', patches.d.FaceAlpha, ...
        'EdgeColor', patches.d.EdgeColor);
    patch_Rumore_Misura = patch(ax1, patches.n.XData, patches.n.YData,'r', ...
        'FaceAlpha', patches.n.FaceAlpha, ...
        'EdgeColor', patches.n.EdgeColor);
    patch_Tempo_assesta = patch(ax1, patches.t.XData, patches.t.YData,'b', ...
        'FaceAlpha', patches.t.FaceAlpha, ...
        'EdgeColor', patches.t.EdgeColor);

    hold(ax1,'on');

    % 3. Funzione anello candidata
    L_Modulo = semilogx(ax1,NaN,NaN,'Color',[1, 0.5, 0], 'LineWidth', 1, ...
        'Tag','L_Modulo');

    % 1.2 Grafico FASE
    G_Fase = semilogx(ax2, guadagno_X,fase_Y, 'r-', 'LineWidth', 1);
    grid(ax2, 'on');
    title(ax2, 'Phase Response');
    ylabel(ax2, 'Phase [deg]');
    xlabel(ax2, 'Frequency [rad/s]');
    % patches 
    patch_Margine_fase = patch(ax2, patches.m.XData, patches.m.YData,'g', ...
        'FaceAlpha', patches.m.FaceAlpha, ...
        'EdgeColor', patches.m.EdgeColor);

    % 3. Funzione anello candidata
    hold(ax2,'on');
    L_Fase = semilogx(ax2,  NaN,NaN, 'Color',[1, 0.5, 0], 'LineWidth', 1, ...
        'Tag','L_Fase');

end
