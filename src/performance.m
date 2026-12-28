function PF = performance(v, geo, AE, W_str, C)
% PERFORMANCE  XDSM step 5. Breguet with the MTOW build-up substituted (guide Step 8).
%   C_D,A-W = C_D,A-W,ref * S_ref / S
%   L/D = C_L / (C_D,wing + C_D,A-W)
%   k = 1 - 0.938 * exp(-R C_T / (V L/D)),  C_T = C_T,ref / eta
%   W_fuel = k/(1-k) (W_A-W + W_str),  MTOW = W_A-W + W_str + W_fuel
% Output: PF.Wfuel, PF.MTOW, PF.LD, PF.k, PF.CT, PF.eta, PF.CD_AW, PF.D_AW
% TODO


M = v.M;         % Retrieve cruise flow conditions
H = v.H;
[rho, a, ~, ~, ~] = isa_atm(H);
V = M * a;
q = 0.5 * rho * V^2;

% Determine wingless drag from eq.17
CD_AW = C.CD_AW_ref * C.S_ref / geo.S;  %C.CD_AW_ref & C.S_ref do not exist yet
D_AW = CD_AW * q * geo.S;

% Determine lift over drag using equ.16
LD = AE.CL / (AE.CD + CD_AW);

% Determine thrust efficiency from eq. 15b
eta = exp(-(V - C.V_ref)^2 / 9800 - (H - C.H_ref)^2 / 12500000);
C_T = C.CT_ref / eta;

% Determine variable k from the Breguet equation eq. 12b
k = 1 - 0.938 * exp(-C.R * C_T / (V * LD));

% Determine the weight of the fuel for k from eq14
Wfuel = k / (1 - k) * (W_str + C.W_AW);  %Check name of str.
% C.WA_W does not yet exist
V_fuel = Wfuel / C.rho_fuel;



% Determine MTOW from eq 18
MTOW = C.W_AW+ Wfuel + W_str;
WS = MTOW / geo.S;
CO2 = Wfuel * C.CO2;

PF.CO2 = CO2;
PF.Wfuel = Wfuel;
PF.MTOW = MTOW;
PF.LD = LD;
PF.k = k;
PF.CT = C_T;
PF.eta = eta;
PF.CD_AW = CD_AW;
PF.D_AW = D_AW;
PF.V_fuel = V_fuel;
PF.WS = WS;
end
