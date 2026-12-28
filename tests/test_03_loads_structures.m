%% Test 03 – Q3D inviscid at n_max*MTOW_ref, then EMWET
% Check: .init/.load/.dat look like the Tutorial 7 Fokker 50 files, .weight is read correctly
clear; clc; close all;
addpath(genpath('src')); addpath('post');
if ~exist('results','dir'), mkdir('results'); end

tic

C = constants();
xhat0=(C.x0 - C.lb)./(C.ub - C.lb);
v0= unscale(xhat0, C); %"unnormalised"initial vector
geo0 = geometry(v0, C);
LD = loads(v0, geo0, C.MTOW_ref, C);
Wstr_ref= structures(v0, geo0, LD, C.MTOW_ref, C.Wfuel_ref, C);

elpased = toc;