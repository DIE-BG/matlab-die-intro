% AR(1) trimestral de inflación interanual con un índice de precios observado.
!measurement_variables
    m_ln_cpi

!measurement_equations
    % Observación exacta de 100*log(IPC), sin error de medida.
    m_ln_cpi = ln_cpi;

!transition_variables
    ln_cpi, d4_ln_cpi

!transition_shocks
    w_d4_ln_cpi

!parameters
    d4_ln_cpi_ss, rho

!transition_equations
    % Identidad: inflación interanual = ln_cpi - ln_cpi{-4}.
    % Se escribe despejando el nivel para mostrar cómo se reconstruye el IPC.
    ln_cpi = ln_cpi{-4} + d4_ln_cpi;

    % La inflación es estacionaria si |rho| < 1, no así el nivel del IPC.
    d4_ln_cpi = d4_ln_cpi_ss + rho*(d4_ln_cpi{-1} - d4_ln_cpi_ss) + w_d4_ln_cpi;
