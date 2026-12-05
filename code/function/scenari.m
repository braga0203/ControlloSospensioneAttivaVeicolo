

function scenari(magnitude,phase,patches)
    % --- CONFIGURAZIONE INIZIALE BODE SCOMPOSTO
   
    % Create figure and subplots
    fig = figure('Name', 'Bode Diagram');
    ax1 = subplot(2,1,1);
    ax2 = subplot(2,1,2);

    % -- Guadagno
    c_Guadagno = semilogx(ax1, NaN, NaN, 'b-', 'LineWidth', 1.5);
    grid(ax1, 'on');
    title(ax1, 'Magnitude Response');
    ylabel(ax1, 'Magnitude [dB]');
    xlabel(ax1, 'Frequency [rad/s]');

    % zoom
    xlim(ax_mag, [1e-4, 1e4]);
    xlim(ax_phase, [1e-4, 1e4]);

    % -- FASE
    c_Fase = semilogx(ax2, NaN, NaN, 'r-', 'LineWidth', 1.5);
    grid(ax2, 'on');
    title(ax2, 'Phase Response');
    ylabel(ax2, 'Phase [deg]');
    xlabel(ax2, 'Frequency [rad/s]');

    % zoom
    ylim(ax_mag, [-100, 20]);
    ylim(ax_phase, [-180, 20]);
    updateBodePlot;
    function updateBodePlot(~,~)

        % Remove 3D singleton dimensions
        mag_vec = squeeze(magnitude);
        phase_vec = squeeze(phase);

        % 1. Frequency vector (logarithmically spaced)
        if nargin < 6 || isempty(omega_range)
            w = logspace(-2, 4, 1000); % 10^-2 rad/s to 10^4 rad/s
        else
            w = omega_range;
        end

      

        % 3. Extract Magnitude (dB) and Phase (Degrees)
        guadagno_Y = 20 * log10(mag_vec);  % Magnitude in dB
        fase_Y = unwrap(phase_vec) * (180/pi); % Phase in degrees (unwrapped)
        guadagno_X = w;

        % 4. Efficiently update plot object properties
        % Option A: Using set()
        set(c_Guadagno, 'XData', guadagno_X, 'YData', guadagno_Y);
        set(c_Fase, 'XData', guadagno_X, 'YData', fase_Y);

        % Render changes immediately inside interactive UI callbacks
        drawnow limitrate;
    end
end
