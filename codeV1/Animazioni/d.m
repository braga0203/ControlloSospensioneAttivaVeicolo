%w_c_min = omega_c_min; w_c_max = omega_c_max;
%M_f_min  = Mf_min;

%tipo_rete='A';
%interactive_slider_plot(w_c_min,w_c_max,M_f_min,GG_e,tipo_rete);
addpath(genpath(['C:\Users\braga\Documents\Matlab\Unibo\ControlliAutomatici' ...
    '\Autonomia_Esercitazioni\Controllo_sospensione_attiva_veicolo\codeV1\Animazioni']));

b_rum_d = patch(Bnd_d_x, Bnd_d_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);
b_rum_n = patch(Bnd_n_x, Bnd_n_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);
b_T_a_5 = patch(Bnd_Ta_x, Bnd_Ta_y,'b','FaceAlpha',0.2,'EdgeAlpha',0);
b_Mrg_f = patch(Bnd_Mf_x, Bnd_Mf_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);

patches.d = b_rum_d;
patches.n = b_rum_n;
patches.t = b_T_a_5;
patches.m = b_Mrg_f;

specifiche.w_c_min=omega_c_min;
specifiche.w_c_max=omega_c_max;
specifiche.M_f_min=Mf_min;
specifiche.GG_e=GG_e;

regolatore.RR_d_1=1;
regolatore.RR_d_2=1;
regolatore.RR_d_3=1;
regolatore.RR_d_4=1;
regolatore.RR_d_5=1;

infoBode.magnitude=magnitude;
infoBode.phase=phase;
infoBode.w=w;

scenari(patches,specifiche,regolatore,infoBode);