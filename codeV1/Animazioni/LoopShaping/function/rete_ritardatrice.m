function [tf_rete] = rete_ritardatrice(omega_c_star,M_star,phi_star)
%RETE_RITARDATRICE Summary of this function goes here
%   Detailed explanation goes here
arguments (Input)
    omega_c_star
    M_star
    phi_star
end
arguments (Output)
    tf_rete
end
    tf_rete=1;
    if  M_star <0 || M_star> 1
         return;
    end
    if phi_star <-rad2deg(pi/2) || phi_star >0
        return;
    end

    tau = (cosd(phi_star)-1/M_star)/(omega_c_star*sind(phi_star));
    alpha_tau = (M_star - cosd(phi_star))/(omega_c_star*sind(phi_star));

    alpha = alpha_tau / tau; %ovvia 
    if min(tau,alpha) < 0
       return;
    end
    s=tf('s');
    tf_rete=(1 + alpha * tau*s)/(1 + tau*s);  

end