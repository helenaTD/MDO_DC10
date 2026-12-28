%% Test 05 – calibration + one full MDA at x0
% Check: converges in a few iterations, eps < 1e-6, g1 ~ +0.6 at x0 (expected, see guide)
% Time one MDA: optimisation time ~ 21 MDAs per iteration
%% Setup
clear; clc
addpath(genpath('src')); addpath('post');
load('results/final.mat', 'C');             % calibrated constants (has C.y0, C.CD_AW_ref, ...)
xhat0 = (C.x0 - C.lb) ./ (C.ub - C.lb);
v0    = unscale(xhat0, C);
nRuns = 3;                                   % repeats (each is a full MDA, so keep it small)

%% 1. Full MDA runtime
t = zeros(nRuns, 1);  nIt = zeros(nRuns, 1);
out = mda(v0, C.y0, C);                      % warm-up run, not timed (first call loads code and files)
for k = 1:nRuns
    tic
    out = mda(v0, C.y0, C);
    t(k) = toc;
    nIt(k) = out.nIt;
end
fprintf('\nFull MDA at x0 (%d runs)\n', nRuns);
fprintf('  mean = %.1f s, min = %.1f s, max = %.1f s\n', mean(t), min(t), max(t));
fprintf('  iterations = %d, time per iteration = %.1f s, converged = %d\n', ...
    nIt(end), mean(t)/nIt(end), out.converged);

%% 2. One coupling iteration, split by discipline
yt  = C.y0;
geo = geometry(v0, C);

tic; geo = geometry(v0, C);                                   t_geo  = toc;
tic; LD    = loads(v0, geo, yt(1), C);                        t_ld   = toc;
tic; W_str = structures(v0, geo, LD, yt(1), yt(2), C);        t_str  = toc;
tic; AE    = aerodynamics(v0, geo, yt(1), yt(2), C);          t_aero = toc;
tic; PF    = performance(v0, geo, AE, W_str, C);              t_perf = toc;

tt = [t_geo t_ld t_str t_aero t_perf];
names = {'geometry (once per MDA)', 'loads (Q3D inviscid)', 'structures (EMWET)', ...
    'aerodynamics (Q3D viscous)', 'performance'};
fprintf('\nOne iteration, by discipline\n');
for k = 1:numel(tt)
    fprintf('  %-28s %7.2f s  (%4.1f %%)\n', names{k}, tt(k), 100*tt(k)/sum(tt));
end

%% 3. Cost estimate for the optimisation
nx = numel(xhat0);
fprintf('\nOne gradient (forward FD) = %d MDA runs = %.0f min\n', nx, nx*mean(t)/60);
fprintf('30 iterations at ~%d evaluations each = %.1f hours\n', nx+1, 30*(nx+1)*mean(t)/3600);