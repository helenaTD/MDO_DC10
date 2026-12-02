function PF = performance(v, geo, AE, W_str, C)
% PERFORMANCE  XDSM step 5. Breguet with the MTOW build-up substituted (guide Step 8).
%   C_D,A-W = C_D,A-W,ref * S_ref / S
%   L/D = C_L / (C_D,wing + C_D,A-W)
%   k = 1 - 0.938 * exp(-R C_T / (V L/D)),  C_T = C_T,ref / eta
%   W_fuel = k/(1-k) (W_A-W + W_str),  MTOW = W_A-W + W_str + W_fuel
% Output: PF.Wfuel, PF.MTOW, PF.LD, PF.k, PF.CT, PF.eta, PF.CD_AW, PF.D_AW

% TODO
end
