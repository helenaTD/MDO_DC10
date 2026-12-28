%% main script 
%Run from the repo root folder so Q3D and EMWET find their files.
clear; clc; close all;
clear evalDesign% resetcache
addpath(genpath('src')); addpath('post');
if ~exist('results','dir'), mkdir('results'); end

tic


global HIST
HIST = struct('iter',[],'f',[],'g',[],'x',[],'foo',[],'cviol',[],'fevals',[]);

% 1.Initialisee: Constants, bounds, initial design
C = constants();
xhat0=(C.x0 - C.lb)./(C.ub - C.lb); %normalised initial design
v0= unscale(xhat0, C); %"unnormalised"initial vector
geo0 = geometry(v0, C);

% 2.calibration with reference design 
% get C_D,A-W,ref and D_A-W,ref, W_A-W, one MDA at x0-> C.Wfuel0, C.y0, C.WS_ref

% get A-W drag (Q3D viscous at ref cruise with refweights)
AE0 = aerodynamics(v0, geo0, C.MTOW_ref, C.Wfuel_ref, C);
C.q_ref= AE0.q;
C.S_ref= geo0.S;
C.CD_AW_ref= AE0.CL/C.LD_ref - AE0.CD;               
C.D_AW_ref= C.CD_AW_ref*C.q_ref*C.S_ref;%[N]
% A-W weight (wing weight of the ref design at the ref loads)
LD0= loads(v0, geo0, C.MTOW_ref, C);
Wstr_ref= structures(v0, geo0, LD0, C.MTOW_ref, C.Wfuel_ref, C);
C.W_AW= C.MTOW_ref - C.Wfuel_ref - Wstr_ref;% [kg] now constant

%one full MDA at x0
out0 = mda(v0, [C.MTOW_ref, C.Wfuel_ref], C);
C.Wfuel0 = out0.PF.Wfuel; % normalise f= 1 at x0
C.y0 = out0.y;% start guess for every MDA
C.WS_ref = C.MTOW_ref/geo0.S;

fprintf('Calibration: W_AW = %.0f kg, CD_AW,ref = %.5f, W_str,ref = %.0f kg\n', C.W_AW, C.CD_AW_ref, Wstr_ref);
fprintf('MDA at x0: %d it, MTOW = %.0f kg, W_fuel = %.0f kg\n', out0.nIt, out0.y(1), out0.y(2));

% 3. Optimisation 
opts = optimoptions('fmincon', 'Algorithm', 'sqp', 'Display', 'iter', ...
    'FiniteDifferenceType', 'forward', 'FiniteDifferenceStepSize', 1e-2, ...   
    'ConstraintTolerance', 1e-3, 'OptimalityTolerance', 1e-3, 'StepTolerance', 1e-4, ...
    'MaxIterations', 30, 'MaxFunctionEvaluations', 1500, 'FunValCheck', 'off', ...
    'OutputFcn', @(xh, ov, st) logIter(xh, ov, st, C)); %SQP, forward FD, step from the step-size study, OutputFcn = logIter

n = numel(xhat0); %n of design variables
tic; %get time to see how long optim run takes
[xhat_opt, f_opt, exitflag, output] = fmincon(@(xh) objFun(xh, C), xhat0, [], [], [], [], zeros(1,n), ones(1,n), @(xh) conFun(xh, C), opts);
%note bounds are 0 to 1 bc the real bounds are already built into the normalisation
T_run = toc;

%4.RUNN
out_init = evalDesign(xhat0, C);
out_opt  = evalDesign(xhat_opt, C);
save('results/final.mat', 'xhat_opt', 'f_opt', 'exitflag', 'output', 'T_run', ...
    'out_init', 'out_opt', 'opts', 'C');

elpased = toc;
HIST.time = elapsed;

%5. Display Results
makePlots(out_init, out_opt, HIST, C);
makeTables(out_init, out_opt, HIST, C);