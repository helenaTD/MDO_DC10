%% MDO DC-10-30 – Group 9 – main script (XDSM step 0 / 11)
% Run from the repo root folder so Q3D and EMWET find their files.
clear; clc; close all;
clear evalDesign                       % reset the persistent cache
addpath(genpath('src')); addpath('post');
if ~exist('results','dir'), mkdir('results'); end

global HIST
HIST = struct('iter',[],'f',[],'g',[],'x',[],'foo',[],'cviol',[],'fevals',[]);

%% 1. Constants, bounds, initial design
C = constants();
xhat0 = (C.x0 - C.lb)./(C.ub - C.lb);  % normalised initial design (report Eq. 9-10)
v0 = unscale(xhat0, C);
geo0 = geometry(v0, C);

%% 2. Calibration at the reference design (guide Step 10)
% TODO: C_D,A-W,ref and D_A-W,ref (Q3D viscous at reference cruise, (L/D)_ref = 16)
% TODO: W_A-W = MTOW_ref - W_fuel,ref - W_str,ref (EMWET at reference loads)
% TODO: one MDA at x0 -> C.Wfuel0, C.y0, C.WS_ref

%% 3. Optimisation (guide Step 11)
% TODO: optimoptions (SQP, forward FD, step from the step-size study, OutputFcn = logIter)
% TODO: tic; fmincon(@(xh) objFun(xh,C), xhat0, [],[],[],[], lb, ub, @(xh) conFun(xh,C), opts); toc

%% 4. Post-processing (guide Step 12)
% TODO: evaluate initial and optimum, save results/final.mat, makeTables, makePlots
