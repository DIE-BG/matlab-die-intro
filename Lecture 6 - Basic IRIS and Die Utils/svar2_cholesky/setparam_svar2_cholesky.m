function [parameters, calibration] = setparam_svar2_cholesky()
%SETPARAM_SVAR2_CHOLESKY Calibrate the quarterly two-variable Cholesky SVAR(1).
%   [PARAMETERS, CALIBRATION] = SETPARAM_SVAR2_CHOLESKY() converts an
%   illustrative reduced form into parameters for MODEL_SVAR2_CHOLESKY.MOD.
%
%   Inputs:
%       None.
%
%   Outputs:
%       PARAMETERS - Scalar IRIS assignment struct with psi_i, b_0_ij,
%           b_1_ij, and the two unit standard deviations std_w_*.
%       CALIBRATION - Scalar struct with 2-by-2 A1 (one-quarter lag matrix),
%           Sigma_e (reduced-form innovation covariance in squared and cross
%           rate units), P (impact in rate units of a unit structural shock),
%           and 2-by-1 ssvals (long-run rates). Rows and columns follow
%           d4_ln_cpi_star (100 times the four-quarter log price change),
%           then i_star (interest rate in percent per annum).
%
%   With $P=\operatorname{chol}(\Sigma_e,\text{lower})$, use $B_0=P^{-1}$,
%   $B_1=B_0 A_1$, and $\psi=B_0(I-A_1)x_{ss}$. Structural shocks have
%   unit variance; the rows of B0 are not rescaled to unit diagonal.
%   A non-positive-definite covariance or unstable A1 raises an error.
%   No data are estimated; this function does not change files or the RNG.
%
%   Example:
%       [parameters, calibration] = setparam_svar2_cholesky();
%
%   See also CHOL, ASSIGN, PLOT_IRF_SVAR2_CHOLESKY.

    % Valores inventados en orden (inflación interanual, tasa de política).
    % Conservamos el cero de OSST: la tasa rezagada no entra en inflación.
    A1 = [0.60, 0.00; ...
          0.25, 0.70];
    Sigma_e = [0.25, 0.10; ...
               0.10, 0.16];
    LONG_RUN_RATES = [2; 3];

    % El VAR de tasas debe ser estable. Esta condición no elimina las
    % raíces estacionales que introduce la identidad del nivel de precios.
    assert(all(abs(eig(A1)) < 1), 'Lecture6:SVAR2:UnstableVAR', ...
        'La matriz de rezagos del VAR de tasas debe tener raíces dentro del círculo unitario.');
    [P, chol_flag] = chol(Sigma_e, 'lower');
    assert(chol_flag == 0, 'Lecture6:SVAR2:InvalidCovariance', ...
        'Sigma_e debe ser definida positiva para la identificación de Cholesky.');

    % La forma reducida tiene intercepto (I-A1)*x_ss. Multiplicamos cada
    % término por B0, de modo que P sigue siendo la matriz de impacto.
    B0 = P \ eye(2);
    B1 = B0 * A1;
    psi = B0 * (eye(2) - A1) * LONG_RUN_RATES;

    % Los nombres deben coincidir con la especificación .mod. IRIS crea
    % automáticamente std_w_* a partir de cada choque declarado.
    parameters = struct( ...
        'psi_1', psi(1), 'psi_2', psi(2), ...
        'b_0_11', B0(1,1), 'b_0_12', B0(1,2), 'b_0_21', B0(2,1), 'b_0_22', B0(2,2), ...
        'b_1_11', B1(1,1), 'b_1_12', B1(1,2), 'b_1_21', B1(2,1), 'b_1_22', B1(2,2), ...
        'std_w_d4_ln_cpi_star', 1, 'std_w_i_star', 1);
    calibration = struct('A1', A1, 'Sigma_e', Sigma_e, 'P', P, 'ssvals', LONG_RUN_RATES);
end
