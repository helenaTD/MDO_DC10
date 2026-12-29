%% Test: runtime of one MDA at x0
clear; clc
addpath(genpath('src')); addpath('post');

%% Constants: current constants() plus the calibration results of the last run
C = constants();                                           % includes q3d_iter and any other new field
S = load('results/final.mat', 'C');
calFields = {'q_ref', 'S_ref', 'CD_AW_ref', 'D_AW_ref', 'W_AW', 'Wfuel0', 'y0', 'WS_ref'};
for k = 1:numel(calFields)
    C.(calFields{k}) = S.C.(calFields{k});
end

xhat0 = (C.x0 - C.lb) ./ (C.ub - C.lb);
v0    = unscale(xhat0, C);

%% Time one MDA
doWarmup = false;                                          % true: run once first, so file loading is not timed
if doWarmup, mda(v0, C.y0, C); end

tStart = tic;
out = mda(v0, C.y0, C);
tMDA = toc(tStart);

%% Results
f  = out.PF.Wfuel / C.Wfuel0;
g  = [out.PF.V_fuel/(C.f_tank*out.geo.V_tank) - 1;
      out.PF.MTOW/C.MTOW_ref - 1;
      out.PF.WS/C.WS_ref - 1];

fprintf('\nOne MDA at x0\n');
fprintf('  time = %.1f s, coupling iterations = %d, error = %.1e, converged = %d\n', ...
        tMDA, out.nIt, out.err, out.converged);
fprintf('  f = %.4f, g = [%+.3f %+.3f %+.3f]\n', f, g);
fprintf('  MTOW = %.0f kg, W_fuel = %.0f kg\n', out.y(1), out.y(2));

%% Cost estimate for the optimisation (serial)
nx = numel(xhat0);
fprintf('\nOne gradient sweep = %d MDA runs = %.1f min\n', nx, nx*tMDA/60);
fprintf('30 iterations at ~%d evaluations each = %.1f hours\n', nx+1, 30*(nx+1)*tMDA/3600);