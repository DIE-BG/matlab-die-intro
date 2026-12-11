function parameters = setparam_ar1_cpi()
%SETPARAM_AR1_CPI Return the quarterly calibration of the CPI example.
%   PARAMETERS = SETPARAM_AR1_CPI() returns fixed values, not estimates.
%
%   Inputs:
%       None.
%
%   Outputs:
%       PARAMETERS - Scalar struct with d4_ln_cpi_ss (long-run year-over-year
%           inflation in 100 times log-change units, 4), rho (dimensionless
%           quarterly persistence, 0.70), and std_w_d4_ln_cpi (shock standard
%           deviation in the same units as inflation, 0.40).
%
%   The AR(1) acts on $\pi_t = 100\log(CPI_t/CPI_{t-4})$, not on the
%   price level. The shock enters additively in the units of $\pi_t$.
%   The function does not change the workspace, RNG, or files.
%
%   Example:
%       parameters = setparam_ar1_cpi();
%
%   See also MODEL, ASSIGN, FORECAST_AR1_CPI, GENERATE_DATA_AR1_CPI.

    parameters = struct('d4_ln_cpi_ss', 4, 'rho', 0.70, 'std_w_d4_ln_cpi', 0.40);
end
