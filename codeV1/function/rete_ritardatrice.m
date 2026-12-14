function [tf_rete] = rete_ritardatrice(omega_c_star,M_star,phi_star,verbose)
%RETE_RITARDATRICE Summary of this function goes here
%   Detailed explanation goes here
arguments (Input)
    omega_c_star
    M_star
    phi_star
    verbose=0
end
arguments (Output)
    tf_rete
end

    % Verifico condizioni di ammissibilità
    % Condizioni:
    %   1. Condizione su fase       : -90 < phi_star < 0
    %   2. Condizione su modulo     : 0 < M_star < 1 
    %   2. Condizione fondamentale  : M_star < cosd(phi_star) 
    if verbose
        fprintf('==========================================================\n');
        fprintf('=======[Caratteristiche rete ritardatrice ]==============\n');
        fprintf('==========================================================\n');
        fprintf('Amplificazione a omega_c_star ([%f]): %f\n',omega_c_star,M_star);
        fprintf('Sfasamento a omega_c_star ([%f])    : %f\n',omega_c_star,phi_star);
        fprintf('==========================================================\n');
        fprintf('==============[Condizioni di ammissibilità ]==============\n');
        fprintf('==========================================================\n');
        fprintf('Condizione su fase         : -90 < phi_star ([%f]) < 0°\n',phi_star);
        fprintf('Condizione su modulo       : 0   < M_star   ([%f]) < 1\n',M_star);
        fprintf('Condizione fondamentale    : M_star ([%f]) < cosd(phi_star) ([%f])\n',M_star,cosd(phi_star));
        end
    if  M_star <0 || M_star> 1
        if verbose
            fprintf('M_star minore di 0 o maggiore di 1: %f\n',M_star);
        end
        return;
    end
    if phi_star <-rad2deg(pi/2) || phi_star >0
        if verbose
            fprintf('Phi_star minore di 0 o maggiore di 90°: %f\n',phi_star);
        end
        return;
    end

    %formule di inversione e controllo sui parametri trovati
    tau = (cosd(phi_star)-1/M_star)/(omega_c_star*sind(phi_star));
    alpha_tau = (M_star - cosd(phi_star))/(omega_c_star*sind(phi_star));

    alpha = alpha_tau / tau; %ovvia 
    if min(tau,alpha) < 0
        if verbose
            fprintf('Valori negativi - alpha: %f; tau: %f\n',alpha,tau);
        end
        return;
    end
    if verbose
        fprintf('==========================================================\n');
    end
    s=tf('s');
    tf_rete=(1 + alpha * tau*s)/(1 + tau*s);  

end