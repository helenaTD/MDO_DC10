function out = evalDesign(xhat, C)
% EVALDESIGN  Runs the MDA once per xhat (cache), computes f and g (guide Step 11).
%   f  = W_fuel / W_fuel,0                              (report Eq. 17)
%   g1 = W_fuel/rho_fuel / (f_tank V_tank) - 1          (Eq. 18)
%   g2 = MTOW / MTOW_ref - 1                            (Eq. 19)
%   g3 = (MTOW/S) / (MTOW/S)_ref - 1                    (Eq. 20)
% Failed designs return NaN (FunValCheck off) and store the error message.

% TODO

v = unscale(xhat, C);
MDA = mda(v, [], C);     %potenrially add [] depending on how mda is written to accept no guess entries
PF = MDA.PF;
geo = MDA.geo;
f = PF.Wfuel / C.Wfuel_ref;
g1 = (PF.Wfuel / C.rho_fuel) / (C.f_tank * geo.V_tank) - 1;
g2 = PF.MTOW / C.MTOW_ref - 1;
g3 = (PF.MTOW / geo.S) / (C.MTOW_ref / C.S_ref) - 1;    %C.S_ref does not exist yet
out = struct('f', f, 'g', [g1, g2, g3]);


end
