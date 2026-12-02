%% Test 01 – geometry at x0 (run from repo root)
% Expect: c_r = 10.71 m, S = 338.2 m^2, AR = 7.51, MAC = 7.50 m, V_tank ~ 90-95 m^3
addpath(genpath('src'));
C = constants();
xhat0 = (C.x0 - C.lb)./(C.ub - C.lb);
geo = geometry(unscale(xhat0, C), C);
disp(geo)
% TODO: plot planform + tank, airfoil + spars (also the vector figures for the report)
