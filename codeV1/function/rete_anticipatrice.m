function [tf_rete] = rete_anticipatrice(omega_c_star,M_star,phi_star,verbose)
%RETE_ANTICIPATRICE Summary of this function goes here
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
 

    % 5. Verifico condizioni di ammissibilità
    % Condizioni:
    %   1. Condizione su fase       : 0 < phi_star < 90
    %   2. Condizione su modulo     : 1 < M_star 
    %   2. Condizione fondamentale  : M_star*cosd(phi_star) > 1

   if verbose
    fprintf('==========================================================\n');
    fprintf('=======[Rete anticipatrice ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Amplificazione a omega_c_star ([%f]): %f\n',omega_c_star,M_star);
    fprintf('Sfasamento a omega_c_star ([%f])    : %f\n',omega_c_star,phi_star);
    fprintf('==========================================================\n');
    fprintf('==============[Condizioni di ammissibilità ]==============\n');
    fprintf('==========================================================\n');
    fprintf('Condizione su fase         : 0° < phi_star ([%f]) < 90°\n',phi_star);
    fprintf('Condizione su modulo       : 1  < M_star   ([%f])\n',M_star);
    fprintf('Condizione fondamentale    : 1  < M_star*cosd(phi_star) = ([%f])\n',(M_star*cosd(phi_star)));
    fprintf('==========================================================\n');
   end
    if M_star < 1
        if verbose
        fprintf('[ERRORE]M_star minore di 1: %f\n',M_star);
        end
        return;
    end
    if phi_star <0 || phi_star > rad2deg(pi/2)
        if verbose
        fprintf('[ERRORE]Phi_star minore di 0 o maggiore di 90°: %f\n',phi_star);
        end
        return;
    end


    %formule di inversione e controllo sui parametri trovati
    tau = (M_star - cosd(phi_star))/(omega_c_star*sind(phi_star));
    alpha_tau = (cosd(phi_star) - 1/M_star)/(omega_c_star*sind(phi_star));

    alpha = alpha_tau / tau; %ovvia 
    if min(tau,alpha) < 0
        if verbose
        fprintf('[ERRORE]Valori negativi - alpha: %f; tau: %f\n',alpha,tau);
        end
        return;
    end
    if verbose
    fprintf('==========================================================\n');
    end
    % Il polo ad alta frequenza R_high_frequency lo scelgo con una duplice consegna
    %       1. Filtrare il rumore di misura ad alta frequenza, 
    %           evitando che venga amplificato dall'azione derivativa della rete di anticipo
    %           e inviato agli attuatori.
    %       2. Rendere il regolatore strettamente proprio 
    %           (numero di poli > numero di zeri), garantendone la realizzabilità fisica
    %           e un'adeguata attenuazione alle frequenze molto elevate.

    s=tf('s');
    tf_rete=(1 + tau*s)/(1 + alpha *tau*s);
end