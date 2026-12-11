% SVAR(1) trimestral inspirado en USA2_1 de OSST: inflación, luego tasa.
!measurement_variables
    m_ln_cpi_star, m_i_star

!measurement_equations
    % Observables exactos: nivel de precios en 100*log(índice) y tasa en % anual.
    m_ln_cpi_star = ln_cpi_star;
    m_i_star = i_star;

!transition_variables
    ln_cpi_star, d4_ln_cpi_star, i_star

!transition_shocks
    w_d4_ln_cpi_star, w_i_star

!parameters
    psi_1, psi_2,
    b_0_11, b_0_12, b_0_21, b_0_22,
    b_1_11, b_1_12, b_1_21, b_1_22

!transition_equations
    % La inflación interanual es ln_cpi_star - ln_cpi_star{-4}.
    % Como en OSST, se escribe la identidad despejando el nivel de precios.
    ln_cpi_star = ln_cpi_star{-4} + d4_ln_cpi_star;

    % Bloque estructural B0*x(t) = psi + B1*x(t-1) + w(t).
    % El subíndice de cada coeficiente identifica su fila y columna.
    b_0_11*d4_ln_cpi_star + b_0_12*i_star = ...
        psi_1 + b_1_11*d4_ln_cpi_star{-1} + b_1_12*i_star{-1} + w_d4_ln_cpi_star;
    b_0_21*d4_ln_cpi_star + b_0_22*i_star = ...
        psi_2 + b_1_21*d4_ln_cpi_star{-1} + b_1_22*i_star{-1} + w_i_star;
