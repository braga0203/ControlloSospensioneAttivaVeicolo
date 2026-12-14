%% Animazione LoopShaping da Lanciare dopo Wrapper

b_rum_db_rum_d=patch(Bnd_d_x, Bnd_d_y,'r','FaceAlpha',0.2,'EdgeAlpha',0); 
b_rum_n=patch(Bnd_n_x, Bnd_n_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);
b_T_a_5=patch(Bnd_Ta_x, Bnd_Ta_y,'b','FaceAlpha',0.2,'EdgeAlpha',0);
b_Mrg_f=patch(Bnd_Mf_x, Bnd_Mf_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);

[magnitude,phase,w] = bode(GG_e,{omega_plot_min,omega_plot_max});

grid on, zoom on;
patches.d = b_rum_d;
patches.n = b_rum_n;
patches.t = b_T_a_5;
patches.m = b_Mrg_f;

specifiche.w_c_min=omega_c_min;
specifiche.w_c_max=omega_c_max;
specifiche.M_f_min=Mf_min;

regolatore = struct();
regolatore.Reti = [];
regolatore.estesac= GG_e;
regolatore.current = 1;
% Pre-allocazione pulita di una struct array per 5 reti
for i = 1:5
    regolatore.Reti(i).tf   = tf(1); % Funzione di trasferimento unitaria
    regolatore.Reti(i).tipo = 'N';
end

infoBode.magnitude=magnitude;
infoBode.phase=phase;
infoBode.w=w;

scenari(patches,specifiche,regolatore,infoBode);