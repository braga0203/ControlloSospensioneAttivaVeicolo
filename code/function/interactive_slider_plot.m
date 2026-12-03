

function interactive_slider_plot(w_c_min,w_c_max,Mf_min,GG_e,tipo_rete)
    % --- CONFIGURAZIONE INIZIALE E FIGURA ---
    fig = figure('Name','Interactive Control Plot', ...
                 'NumberTitle', 'off', ...
                 'Position', [100, 100, 950, 550], ...
                 'Color', [0.95 0.95 0.97]);

    % --- ASSI DEL GRAFICO ---
    ax = axes('Parent', fig, ...
              'Units', 'pixels', ...
              'Position', [80, 70, 560, 420]);
    grid(ax, 'on');
    grid(ax, 'minor');
    box(ax, 'on');
    title(ax, 'Condizioni di ammissibilità parametri tuning rete', 'FontSize', 14, 'FontWeight', 'bold');
    xlabel(ax, 'Guadagno introdotto dalla rete', 'FontSize', 11);
    ylabel(ax, 'Sfasamento introdotto dalla rete', 'FontSize', 11);
    
    % Impostazione rigida dei limiti degli assi richiesti
    m_star_max =20;% 1/(abs(evalfr(GG_e,j*w_c_max)));
    xlim(ax, [0, m_star_max]);
    ylim(ax, [-180, +180]);

  

    % Inizializzazione plot (curva condizione di ammisibilita + punto di controllo)
    hold(ax, 'on');
    c_Sfasamento_1 = patch(ax, NaN, NaN, [0.92 0.40 0.20], ...
        'FaceAlpha', 0.3, ...
        'EdgeColor', [0.65 0.15 0.15], ...
        'LineWidth', 1.5, ...
        'DisplayName',  'Regione inammissibile per sfasamento rete inf');
    c_Sfasamento_2 = patch(ax, NaN, NaN, [0.92 0.40 0.20], ...
        'FaceAlpha', 0.3, ...
        'EdgeColor', [0.65 0.15 0.15], ...
        'LineWidth', 1.5, ...
        'DisplayName',  'Regione inammissibile per sfasamento rete sup');
    c_Guadagno = patch(ax, NaN, NaN, [0.85 0.15 0.15], ...
        'FaceAlpha', 0.3, ...
        'EdgeColor', [0.65 0.15 0.15], ...
        'LineWidth', 1.5, ...
        'DisplayName',  'Regione inammissibile per guadagno rete');

    c_ALPHATAU = patch(ax, NaN, NaN,[0.55 0.05 0.20], ...
        'FaceAlpha', 0.3, ...
        'EdgeColor', [0.65 0.15 0.15], ...
        'LineWidth', 1.5, ...
        'DisplayName','Regione inammissibile per caratteristiche rete');

    tuningPoint = plot(ax, NaN, NaN, 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 7, 'DisplayName', 'Tuning rete');
    legend(ax, 'Location', 'southeast');

    % --- VALORI PREDEFINITI E LIMITI SLIDER ---
    wc_min_init = w_c_min;  wc_max_init = w_c_max; wc_val_init =w_c_min;
    
    mf_min_init = Mf_min;   mf_max_init = 180; mf_val_init = Mf_min;

    mag_omega_c_star = abs(evalfr(GG_e,j*wc_val_init)); % |G(j*omega_c_star)|
    m_star_init = 1/mag_omega_c_star ;% 10^(-mag_omega_c_star_db/20);

    arg_omega_c_star = rad2deg(angle(evalfr(GG_e,j*wc_val_init))); % arg(G(j*omega_c_star))
    phi_star_init = mf_val_init - 180 - arg_omega_c_star;
    
    % --- PANNELLO CONTROLLI (destra) ---
    pnl = uipanel('Parent', fig, ...
                  'Title', ' Parametri di Controllo ', ...
                  'FontSize', 11, ...
                  'FontWeight', 'bold', ...
                  'Units', 'pixels', ...
                  'Position', [660, 40, 260, 460], ...
                  'BackgroundColor', [1 1 1]);

    % Testo per limiti Min e Max di w_c
    uicontrol('Parent', pnl, 'Style', 'text', 'String', sprintf('Min: %.1f', wc_min_init), ...
        'Position', [15, 365, 100, 20], 'HorizontalAlignment', 'left', ...
        'BackgroundColor', [1 1 1], 'ForegroundColor', [0.4 0.4 0.4]);
    uicontrol('Parent', pnl, 'Style', 'text', 'String', sprintf('Max: %.1f', wc_max_init), ...
        'Position', [140, 365, 100, 20], 'HorizontalAlignment', 'right', ...
        'BackgroundColor', [1 1 1], 'ForegroundColor', [0.4 0.4 0.4]);
    
    % --- CONTROLLI OMEGA_C (w_c) ---
    uicontrol('Parent', pnl, 'Style', 'text', 'String', 'Frequenza w_c*:', ...
              'Position', [15, 410, 120, 20], 'HorizontalAlignment', 'left', ...
              'BackgroundColor', [1 1 1], 'FontWeight', 'bold');
    txt_wc_val = uicontrol('Parent', pnl, 'Style', 'text', 'String', num2str(wc_val_init), ...
                           'Position', [150, 410, 80, 20], 'HorizontalAlignment', 'right', ...
                           'BackgroundColor', [1 1 1], 'ForegroundColor', [0 0.4 0.8]);

    sld_wc = uicontrol('Parent', pnl, 'Style', 'slider', ...
                       'Min', wc_min_init, 'Max', wc_max_init, 'Value', wc_val_init, ...
                       'Position', [15, 390, 225, 20], ...
                       'Callback', @updatePlot);

    % Testo  per limiti Min e Max di M_f
    uicontrol('Parent', pnl, 'Style', 'text', 'String', sprintf('Min: %.1f°', mf_min_init), ...
        'Position', [15, 295, 100, 20], 'HorizontalAlignment', 'left', ...
        'BackgroundColor', [1 1 1], 'ForegroundColor', [0.4 0.4 0.4]);
    uicontrol('Parent', pnl, 'Style', 'text', 'String', sprintf('Max: %.1f°', mf_max_init), ...
        'Position', [140, 295, 100, 20], 'HorizontalAlignment', 'right', ...
        'BackgroundColor', [1 1 1], 'ForegroundColor', [0.4 0.4 0.4]);
    % --- CONTROLLI MARGINE DI FASE (M_f) ---
    uicontrol('Parent', pnl, 'Style', 'text', 'String', 'Margine M_f* (°):', ...
              'Position', [15, 340, 120, 20], 'HorizontalAlignment', 'left', ...
              'BackgroundColor', [1 1 1], 'FontWeight', 'bold');
    txt_mf_val = uicontrol('Parent', pnl, 'Style', 'text', 'String', num2str(mf_val_init), ...
                           'Position', [150, 340, 80, 20], 'HorizontalAlignment', 'right', ...
                           'BackgroundColor', [1 1 1], 'ForegroundColor', [0 0.4 0.8]);

    sld_mf = uicontrol('Parent', pnl, 'Style', 'slider', ...
                       'Min', mf_min_init, 'Max', mf_max_init, 'Value', mf_val_init, ...
                       'Position', [15, 320, 225, 20], ...
                       'Callback', @updatePlot);

   
    % --- CONTROLLI PARAMETRI TUNING
    uicontrol('Parent', pnl, 'Style', 'text', 'String', 'Fattore di Guadagno rete M* (lin):', ...
        'Position', [15, 270, 120, 30], 'HorizontalAlignment', 'left', ...
        'BackgroundColor', [1 1 1], 'FontWeight', 'bold');
    txt_m_star_val = uicontrol('Parent', pnl, 'Style', 'text', 'String', num2str(m_star_init), ...
        'Position', [150, 270, 80, 30], 'HorizontalAlignment', 'right', ...
        'BackgroundColor', [1 1 1], 'ForegroundColor', [0 0.4 0.8]);

    uicontrol('Parent', pnl, 'Style', 'text', 'String', 'Sfasamento rete phi*:', ...
        'Position', [15, 230, 120, 30], 'HorizontalAlignment', 'left', ...
        'BackgroundColor', [1 1 1], 'FontWeight', 'bold');
    txt_phi_star_val = uicontrol('Parent', pnl, 'Style', 'text', 'String', num2str(phi_star_init), ...
        'Position', [150, 230, 80, 30], 'HorizontalAlignment', 'right', ...
        'BackgroundColor', [1 1 1], 'ForegroundColor', [0 0.4 0.8]);

    % --- Condizioni RETE
    if tipo_rete=='R'
        Cond_guadagno   = sprintf('0 < M* [%f] < 1', m_star_init);
        Cond_sfasamento = sprintf('-90° < phi* [%f°] < 0°',phi_star_init);
        Cond_rete       = sprintf('M* (%f) < cos(phi*) [%f]', m_star_init,cosd(phi_star_init));
    else
        Cond_guadagno   = sprintf('1 < M* [%f] ', m_star_init);
        Cond_sfasamento = sprintf('0° < phi* [%f°] < 90°', phi_star_init);
        Cond_rete       = sprintf('1/M* [%f] < cos(phi*) [%f]',(1/m_star_init),cosd(phi_star_init));
    end

    uicontrol('Parent', pnl, 'Style', 'text', 'String', 'Condizione guadagno:', ...
        'Position', [15, 190, 220, 30], 'HorizontalAlignment', 'left', ...
        'BackgroundColor', [1 1 1], 'FontWeight', 'bold');
    txt_Cond_guadagno = uicontrol('Parent', pnl, 'Style', 'text', 'String',Cond_guadagno, ...
        'Position', [15, 170, 220, 30], 'HorizontalAlignment', 'right', ...
        'BackgroundColor', [1 1 1], 'ForegroundColor', [0 0.4 0.8]);

    uicontrol('Parent', pnl, 'Style', 'text', 'String', 'Condizione sfasamento:', ...
        'Position', [15, 150, 220, 30], 'HorizontalAlignment', 'left', ...
        'BackgroundColor', [1 1 1], 'FontWeight', 'bold');
    txt_Cond_sfasamento = uicontrol('Parent', pnl, 'Style', 'text', 'String', Cond_sfasamento, ...
        'Position', [15, 130, 220, 30], 'HorizontalAlignment', 'right', ...
        'BackgroundColor', [1 1 1], 'ForegroundColor', [0 0.4 0.8]);

    uicontrol('Parent', pnl, 'Style', 'text', 'String', 'Condizione alpha-tau rete:', ...
        'Position', [15, 110, 220, 30], 'HorizontalAlignment', 'left', ...
        'BackgroundColor', [1 1 1], 'FontWeight', 'bold');
    txt_Cond_rete = uicontrol('Parent', pnl, 'Style', 'text', 'String',Cond_rete, ...
        'Position', [15, 90, 220, 30], 'HorizontalAlignment', 'right', ...
        'BackgroundColor', [1 1 1], 'ForegroundColor', [0 0.4 0.8]);

    % --- RIGENERAZIONE GRAFICO CONTINUA (LISTENERS) ---
    addlistener(sld_wc, 'ContinuousValueChange', @updatePlot);
    addlistener(sld_mf, 'ContinuousValueChange', @updatePlot);

    % Primo tracciamento al caricamento
    updatePlot();

    % --- FUNZIONI DI CALLBACK ---

    function updatePlot(~, ~)
        % Lettura valori correnti dagli slider
        w_c = get(sld_wc, 'Value');
        M_f = get(sld_mf, 'Value');

        M_star = 1/(abs(evalfr(GG_e,j*w_c)));
        phi_star = M_f - 180 - rad2deg(angle(evalfr(GG_e,j*w_c)));

        % Aggiornamento testo informativo
        set(txt_wc_val, 'String', sprintf('%.2f rad/s', w_c));
        set(txt_mf_val, 'String', sprintf('%.1f°', M_f));
        
        % Aggiornamento tuning
        set(txt_m_star_val, 'String', sprintf('%.2f', M_star));
        set(txt_phi_star_val, 'String', sprintf('%.1f°', phi_star));

        % Aggiornamento valori condizioni
        if tipo_rete=='R'
            Cond_guadagno   = sprintf('0 < M* [%f] < 1', M_star);
            Cond_sfasamento = sprintf('-90° < phi* [%f°] < 0°', phi_star);
            Cond_rete       = sprintf('M* (%f) < cos(phi*) [%f]', M_star,cosd(phi_star));
        else
            Cond_guadagno   = sprintf('1 < M* [%f] ', M_star);
            Cond_sfasamento = sprintf('0° < phi* [%f°] < 90°', phi_star);
            Cond_rete       = sprintf('1/M* [%f] < cos(phi*) [%f]',(1/M_star),cosd(phi_star));
        end
        set(txt_Cond_guadagno, 'String', Cond_guadagno);
        set(txt_Cond_sfasamento, 'String', Cond_sfasamento);
        set(txt_Cond_rete, 'String', Cond_rete);

        % Aggiornamento colori condizioni
        rosso = [0.8 0 0];
        blue =[0 0.4 0.8];
        if tipo_rete=='R'
            if  M_star <0 || M_star> 1
                set(txt_Cond_guadagno,'ForegroundColor',rosso);
            else
                set(txt_Cond_guadagno,'ForegroundColor',blue);
            end
            if phi_star <-rad2deg(pi/2) || phi_star >0
                set(txt_Cond_sfasamento,'ForegroundColor',rosso);
            else
                set(txt_Cond_sfasamento,'ForegroundColor',blue);
            end
            if (M_star>cosd(phi_star))
                set(txt_Cond_rete,'ForegroundColor',rosso);
            else
                set(txt_Cond_rete,'ForegroundColor',blue);
            end
        else
            if M_star < 1
                set(txt_Cond_guadagno,'ForegroundColor',rosso);
            else 
                set(txt_Cond_guadagno,'ForegroundColor',blue);
            end
            if phi_star <0 || phi_star > rad2deg(pi/2)
                set(txt_Cond_sfasamento,'ForegroundColor',rosso);
            else 
                set(txt_Cond_sfasamento,'ForegroundColor',blue);
            end
            if (M_star*cosd(phi_star))<1
                set(txt_Cond_rete,'ForegroundColor',rosso);
            else 
                set(txt_Cond_rete,'ForegroundColor',blue);
            end
        end
        set(txt_Cond_guadagno, 'String', Cond_guadagno);
        set(txt_Cond_sfasamento, 'String', Cond_sfasamento);
        set(txt_Cond_rete, 'String', Cond_rete);
        %qui mappatura ?
        set(tuningPoint, 'XData', M_star, 'YData', phi_star);
        if tipo_rete == 'R'
            % --- RETE RITARDATRICE ('R') ---
            xlim(ax, [0, 1.1]);
            ylim(ax, [-100, 10]);

            % Zone di inammissibilità rettangolari
            guadagno_X = [1, 1, m_star_max, m_star_max];
            guadagno_Y = [-180, 180, 180, -180];

            sfasamento_1_X = [0, 0, m_star_max, m_star_max];
            sfasamento_1_Y = [-180, -90, -90, -180];

            sfasamento_2_X = [0, 0, m_star_max, m_star_max];
            sfasamento_2_Y = [0, 180, 180, 0];
            
            % --- PATCH AMMISSIBILITÀ: M* < cos(\phi*) ---
            % Vettore angoli phi* in gradi (da -90° a 0°)
            phi_vec = linspace(-90, 0, 100);
            
            % Curva limite: M* = cos(\phi*) [Vettore di 100 elementi]
            M_lim = cosd(phi_vec);

            % Poligono chiuso: segue la curva da (-90°, 0) a (0°, 1), poi scende lungo M*=0
            ALPHATAU_X = [M_lim, 0, 0];
            ALPHATAU_Y = [phi_vec, 0, -90];

        else
            % --- RETE ANTICIPATRICE ('A') ---
            xlim(ax, [0.9, 15]);
            ylim(ax, [-10, 100]);

            guadagno_X = [0, 0, 1, 1];
            guadagno_Y = [-180, 180, 180, -180];

            sfasamento_1_X = [0, 0, m_star_max, m_star_max];
            sfasamento_1_Y = [-180, 0, 0, -180];

            sfasamento_2_X = [0, 0, m_star_max, m_star_max];
            sfasamento_2_Y = [90, 180, 180, 90];
            
            % --- PATCH INAMMISSABILITÀ ALPHA-TAU: cos(phi*) < 1/M* ---
            phi_vec = linspace(0, 89, 100); % angoli da 0° a 89°
            M_lim   = 1 ./ cosd(phi_vec);   % curva confine M* = 1/cos(phi*)

            % Poligono inammissibile compreso tra M*=1 e M* = 1/cos(phi*)
            ALPHATAU_X = [1, M_lim, 1];
            ALPHATAU_Y = [0, phi_vec, 89];
        end
        set(c_Guadagno, 'XData', guadagno_X, 'YData', guadagno_Y);
        set(c_Sfasamento_1, 'XData', sfasamento_1_X, 'YData', sfasamento_1_Y);
        set(c_Sfasamento_2, 'XData', sfasamento_2_X, 'YData', sfasamento_2_Y);
        set(c_ALPHATAU, 'XData', ALPHATAU_X, 'YData', ALPHATAU_Y);

        drawnow;
    end
end