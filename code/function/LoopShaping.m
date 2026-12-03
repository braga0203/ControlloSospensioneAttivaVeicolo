
figure(1);
% Sistema esteso
GG_e = RR_s*GG;

% Grafico sistema esteso
figure(4);
hold on;

% specifica rumore uscita
patch(Bnd_d_x, Bnd_d_y,'r','FaceAlpha',0.2,'EdgeAlpha',0); 

% specifica rumore misura
patch(Bnd_n_x, Bnd_n_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);

% specifica tempo di assestamento e sovraelongazione
patch(Bnd_Ta_x, Bnd_Ta_y,'b','FaceAlpha',0.2,'EdgeAlpha',0);

% Diagramma con margini
margin(GG_e,{omega_plot_min,omega_plot_max});

% specifica margine di fase
patch(Bnd_Mf_x, Bnd_Mf_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);
grid on, zoom on;

figure(2);


figure(3);


figure(4);

