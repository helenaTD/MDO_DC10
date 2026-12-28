%% Test 02 – one Q3D viscous run at x0, cruise (time it with tic/toc)
% Check: CL, CD_wing sensible, Res.Section has no NaN, run time per call
clear; clc; close all;
addpath(genpath('src')); addpath('post');
if ~exist('results','dir'), mkdir('results'); end

tic

C = constants();
xhat0=(C.x0 - C.lb)./(C.ub - C.lb);
v0= unscale(xhat0, C); %"unnormalised"initial vector
geo0 = geometry(v0, C);
AE0 = aerodynamics(v0, geo0, C.MTOW_ref, C.Wfuel_ref, C);

elpased = toc;