% AR(1) trimestral: una variable de transición, sin ecuación de medida.
!transition_variables
    x

!transition_shocks
    w_x

!parameters
    x_ss, rho

!transition_equations
    % Con |rho| < 1, el pronóstico sin choques converge a x_ss.
    x = x_ss + rho*(x{-1} - x_ss) + w_x;
