function [rho, a, T, mu, p] = isa_atm(H)
% ISA_ATM  ISA atmosphere at altitude H [m] (guide Step 4).
T0 = 288.15;
p0 = 101325;
g0 = 9.80665;
L = -0.0065;
gamma = 1.4;
R = 287;

if H < 11000
    T = T0 + H * L;
    p = p0 * (T/T0)^(- g0 / (R * L));
else
    T = T0 + 11000 * L;
    ptp = p0 * (T/T0)^(- g0 / (R*L));
    p = ptp * exp(- g0 * (H - 11000) / (R * T));
end

rho = p / (R* T);
a = sqrt(gamma * R * T);
mu  = 1.458e-6 * T.^1.5 / (T + 110.4);

% TODO
end
