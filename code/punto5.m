

%% SIMULINK

%% Parametri necessari a Testare il regolatore sul modello non lineare su simulink
% Gain utilizzato da simulink per prendere solo x(1) di x[x(1),x(2)]
K=[1,0];

%% Bias da aggiungere alle condizioni iniziali per farle variare nel intorno
% dell'equilibrio
bias_x1 = 0;
bias_x2 = bias_x1;
x0 = [x_e(1)+bias_x1;x_e(2)+bias_x2];

%% Esempi di ammpiezze del gradino di ingresso con cui esplorare i
% il range di ampiezza di riferimenti a gradino tali per cui il controllore
% rimane efficace sul sistema non lineare(SIMULINK).
WW_x =[WW_star;WW_star/10;WW_star/2;WW_star*2;WW_star*10;];
WW_efficienza=WW_x(1);