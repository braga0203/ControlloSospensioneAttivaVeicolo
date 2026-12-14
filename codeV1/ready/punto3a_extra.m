%% 5. Effetto mappatura specifiche:

% Diagramma della rappresentazione frequenziale del sistema dinamico
figure(3);
% --- MODULO ---
hold on

% Grafici informativi sul sistema di secondo ordine
xline( w_r , 'y:', 'LineWidth', 0.4);
xline( w_n , 'r:', 'LineWidth', 0.4);
yline( 20*log10(GG_wr) , 'w:', 'LineWidth', 0.4,'HandleVisibility', 'off' );
plot(w_r, 20*log10(GG_wr), 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 4);

% attenuazione rumore uscita
patch(Bnd_d_x, Bnd_d_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);

% attenuazione rumore misura
patch(Bnd_n_x, Bnd_n_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);

% tempo di assestamento 
patch(Bnd_Ta_x, Bnd_Ta_y,'b','FaceAlpha',0.2,'EdgeAlpha',0);

% Diagramma
h_bode = bodeplot(GG, {omega_plot_min, omega_plot_max});

% --- FASE ---
hold on;
% margine di fase
patch(Bnd_Mf_x, Bnd_Mf_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);
grid on, zoom on;

xline(w_n , 'r:', 'LineWidth', 0.4,'HandleVisibility', 'off');
