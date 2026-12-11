function parameters = setparam_ar1()
%SETPARAM_AR1 Return the calibration of the quarterly AR(1) example.
%   PARAMETERS = SETPARAM_AR1() returns fixed values, not estimates.
%
%   Inputs:
%       None.
%
%   Outputs:
%       PARAMETERS - Scalar struct with x_ss (mean in units of x, 2),
%           rho (dimensionless quarterly persistence, 0.75), and
%           std_w_x (shock standard deviation in units of x, 0.50).
%
%   The model is $x_t = x_{ss} + \rho(x_{t-1}-x_{ss}) + w_t$.
%   The shock enters additively and in levels, not in standard deviations.
%   The function does not change the workspace, RNG, or files.
%
%   Example:
%       parameters = setparam_ar1();
%
%   See also MODEL, ASSIGN, FORECAST_AR1, GENERATE_DATA_AR1.

    parameters = struct('x_ss', 2, 'rho', 0.75, 'std_w_x', 0.50);
end
