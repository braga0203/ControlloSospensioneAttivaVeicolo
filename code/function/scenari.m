

function scenari(s,G,patches)
    % --- CONFIGURAZIONE INIZIALE E FIGURA ---
    fig = figure('Name', ['Scenario ' s], ...
             'NumberTitle', 'off', ...
             'Position', [100, 100, 950, 550]);

    % --- GENERAZIONE BODEPLOT ---
    h_bode = bodeplot(G);

    % Personalizzazione delle opzioni del Bodeplot (Titolo e Etichette)
    opts = getoptions(h_bode);
    opts.Title.String =  ['Scenario ' s];
    opts.Title.FontSize = 14;
    opts.Title.FontWeight = 'bold';
    opts.XLabel.String = 'Pulsazione \omega';
    opts.XLabel.FontSize = 10;
    opts.Grid = 'on';
    setoptions(h_bode, opts);

    % --- RECUPERO E IMPOSTAZIONE DEGLI ASSI ---
    axes_handles = findobj(fig, 'Type', 'axes');

    % Identificazione sicura di Modulo e Fase
    if contains(get(get(axes_handles(1), 'YLabel'), 'String'), 'Magnitude')
        ax_mag   = axes_handles(1);
        ax_phase = axes_handles(2);
    else
        ax_mag   = axes_handles(2);
        ax_phase = axes_handles(1);
    end

    % --- LIMITI DEGLI ASSI ---
    ylim(ax_mag, [-100, 20]);
    ylim(ax_phase, [-180, 20]);
    xlim(ax_mag, [1e-4, 1e4]);
    xlim(ax_phase, [1e-4, 1e4]);
end
