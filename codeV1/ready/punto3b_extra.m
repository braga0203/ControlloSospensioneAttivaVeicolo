


%% PROGETTAZIONE del regolatore

% Grafico sistema esteso
figure(5);

% specifica rumore uscita
patch(Bnd_d_x, Bnd_d_y,'r','FaceAlpha',0.2,'EdgeAlpha',0); 

% specifica rumore misura
patch(Bnd_n_x, Bnd_n_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);

% specifica tempo di assestamento e sovraelongazione
patch(Bnd_Ta_x, Bnd_Ta_y,'b','FaceAlpha',0.2,'EdgeAlpha',0);

% Diagramma con margini
%[magnitude,phase,w] = bode(GG_e,{omega_plot_min,omega_plot_max});
margin(GG_e,{omega_plot_min,omega_plot_max});
% specifica margine di fase
patch(Bnd_Mf_x, Bnd_Mf_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);
grid on, zoom on;
