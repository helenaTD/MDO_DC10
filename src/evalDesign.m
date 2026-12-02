function out = evalDesign(xhat, C)
% EVALDESIGN  Runs the MDA once per xhat (cache), computes f and g (guide Step 11).
%   f  = W_fuel / W_fuel,0                              (report Eq. 17)
%   g1 = W_fuel/rho_fuel / (f_tank V_tank) - 1          (Eq. 18)
%   g2 = MTOW / MTOW_ref - 1                            (Eq. 19)
%   g3 = (MTOW/S) / (MTOW/S)_ref - 1                    (Eq. 20)
% Failed designs return NaN (FunValCheck off) and store the error message.

% TODO
end
