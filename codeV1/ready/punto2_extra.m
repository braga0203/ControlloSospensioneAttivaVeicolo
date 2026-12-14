fprintf('Punto 2 extra\n');

%% 3. Grafici

% Grafico degli zero
figure(1);
pzmap(GG);
hold on;grid on; 

% Coordinate polo: s = sigma ± j*w = -xi*wn ± j*wn*sqrt(1 - xi^2)
sigma   = real(pp(1));
w       = imag(pp(1));
rho     = w_n;
theta   = acos(xi);

r_arc = 1.5;                        % Raggio visivo dell'arco
theta_vec = linspace(0, theta, 50); % vettore coordinate tratti arco

% grafici informativi
plot([sigma, sigma], [0, w], 'r:', 'LineWidth', 1.5);   % modulo
plot(-r_arc * cos(theta_vec),r_arc * sin(theta_vec), 'y:', 'LineWidth', 1);        % argomento

plot([0, sigma], [0, w], 'w:', 'LineWidth', 1.5);       % imaginaria
plot([sigma, 0], [w, w], 'g:', 'LineWidth', 1.5);       % reale

text(sigma/2+0.2, w/2 + 0.2, ['$' num2str(rho) '=\omega_n$'], ...
    'FontSize', 12, 'Interpreter', 'latex');
text(-r_arc-0.8, -0.4, ['$' num2str(rad2deg(theta)) '^{\circ}=\arccos(\xi)$'], ...
    'FontSize', 12, 'Interpreter', 'latex');

text(0.15*sigma, w + 0.4, ['$' num2str(w) '=\omega_n\sqrt{1-\xi^2}$'], ...
    'FontSize', 12, 'Interpreter', 'latex');
text(sigma,  - 0.4, ['$' num2str(sigma) '=-\xi\omega_n$'], ...
    'HorizontalAlignment', 'center', 'FontSize', 12, 'Interpreter', 'latex');

% zoom out
xlim([sigma-2, 2]);
ylim([(-w-2), (w + 2)]);


tt = 0:0.01:2*T_a_1;
yy = step(GG,tt);
yy_regime = K_guadagno;

% Grafico risposta ad un gradino
figure(2);
hold on; zoom on;

plot(tt, yy, 'b', 'LineWidth', 1);

% grafici informativi
yline( yy_regime, 'w--', 'LineWidth', 0.4);
yline( yy_regime * 1.01, 'y:', 'LineWidth', 0.4);
yline( yy_regime * 0.99, 'y:', 'LineWidth', 0.4);
yline( yy_regime * 0.95, 'r:', 'LineWidth', 0.4);
yline( yy_regime * 1.05, 'r:', 'LineWidth', 0.4);

xline(info_1.SettlingTime, 'g:', 'LineWidth', 0.4);
xline(info_5.SettlingTime, 'g:', 'LineWidth', 0.4);
yline(yy_regime*(1+ S_percentuale/100), 'm:', 'LineWidth', 0.4);
xline(T_y_max, 'm:', 'LineWidth', 0.4);

title('Risposta ad un gradino unitario');
legend('y(t)', 'Regime', '+1%', '-1%', '+5%', '-5%', ...
    'T_a_1', 'T_a_1', 'S%', 'T_y_max');


xlim([0,2*T_a_1]);
ylim([0,yy_regime*(1+ S_percentuale/100)*1.1]);

% Diagramma di Bode della funzione di trasferimento spostato in punto 3a

