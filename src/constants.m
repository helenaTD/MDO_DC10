function C = constants()
% CONSTANTS  Fixed parameters, reference values, bounds and initial design.
% Design vector (report Eq. 4), 20 entries:
%   x = [Au(1:6), Al(1:6), b, c_kink, c_tip, H, M, s_a, s_f, LE]
%   b is the SEMI-span [m], LE the leading edge sweep [deg].

% Design vector with index of each variable
C.idx.Au     = 1:6;
C.idx.Al     = 7:12;
C.idx.b      = 13;
C.idx.c_kink = 14;
C.idx.c_tip  = 15;
C.idx.H      = 16;
C.idx.M      = 17;
C.idx.s_a    = 18;
C.idx.s_f    = 19;
C.idx.LE     = 20;
C.n_x        = 20;

%initial design x0 
Au0 = [ 0.1878  0.0385  0.2237  0.0554  0.2069  0.2972];  % DSMA-523A at 10% t/c, CST fit
Al0 = [-0.1798 -0.0958 -0.0881 -0.2838 -0.0126  0.2828];
%        b     c_kink  c_tip   H      M     s_a   s_f   LE
rest0 = [25.2  7.5     2.73    9145   0.88  0.575   0.175   37.9];
C.x0  = [Au0, Al0, rest0];   %unite everything

%BOUNDS
dA = 0.05;  %CST coeff +-0.05 around x0
%        b      c_kink  c_tip  H       M      s_a   s_f   LE
lbr  = [20.16  5.5     0.73   8230.5  0.792  0.55  0.15  32.9];
ubr  = [30.24  9.5     4.73   10059.5 0.95   0.65  0.20  42.9];

C.lb = [Au0 - dA, Al0 - dA, lbr]; %lowe
C.ub = [Au0 + dA, Al0 + dA, ubr]; %upper

%FIXED planform parameters 
C.y_kink   = 10.08;    % [m]   spanwise position of the kink
C.TE_in    = 24.7;     % [deg] inboard trailing edge sweep
C.dihedral = 6;        % [deg] NASA CR-3119
C.i_w      = 3;        % [deg] wing incidence at the root
C.eps_kink = -1;       % [deg] twist at the kink (relative to root)
C.eps_tip  = -3;       % [deg] twist at the tip
C.N1 = 0.5;  C.N2 = 1; % CST class function exponents

%% Fuel tank
C.tank_start = 0;      % [-]   tank from the root (fraction of semi-span)
C.tank_end   = 0.85;   % [-]   to 85% of the semi-span
C.f_tank     = 0.93;   % [-]   usable fraction of the tank volume
C.rho_fuel   = 817;    % [kg/m^3]

%% Mission and loads
C.g      = 9.80665;    % [m/s^2]
C.n_max  = 2.5;        % [-]   critical load factor
C.M_MO   = 0.95;       % [-]   Mach for the critical load case (report choice)
C.R      = 5373*1852;  % [m]   design range, 5373 nm
C.CT_ref = 1.8639e-4;  % [1/s] reference SFC (assignment)
C.LD_ref = 16;         % [-]   overall cruise L/D of the reference aircraft
C.CO2    = 3.16;       % [kg CO2 / kg fuel]
%C.CD_AW_ref = 

%% Reference cruise condition (engine is sized for this point, Eq. 14)
C.H_ref = C.x0(C.idx.H);                     % [m]
C.M_ref = C.x0(C.idx.M);                     % [-]
C.T_ref   = 288.15 - 0.0065*C.H_ref;           % ISA troposphere temperature [K]
C.V_ref = C.M_ref*sqrt(1.4*287.05*C.T_ref);    % [m/s] ~266.8 m/s

%% Reference weights (Jenkinson)
C.MTOW_ref  = 263636;  % [kg]
C.Wfuel_ref = 115957;  % [kg]
%C.WA_W = 

%% Structures (EMWET) - material from assignment Table 1
C.E         = 70e9;    % [Pa]
C.rho_mat   = 2800;    % [kg/m^3]
C.sigma_t   = 295e6;   % [Pa] tension
C.sigma_c   = 295e6;   % [Pa] compression
C.rib_pitch = 0.5;     % [m]
C.panel_eff = 0.96;    % [-]  stiffened panel efficiency (Tutorial 7 example), check manual
C.m_eng     = 4050;    % [kg] CF6-50, one wing-mounted engine per wing
C.y_eng     = 8.64;    % [m]  engine position (0.343 of the reference semi-span)

C.q3d_iter  = 150;      % Number of iterations that the viscous Q3D solver runs

%% File names used by EMWET / Q3D
C.name = 'dc10';       % EMWET writes dc10.init, dc10.load, dc10.weight

%% Sanity check
assert(numel(C.x0) == C.n_x && all(C.lb < C.x0) && all(C.x0 < C.ub), ...
    'constants: x0 must lie strictly inside the bounds');
end