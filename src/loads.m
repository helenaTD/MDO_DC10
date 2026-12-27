function LD = loads(v, geo, MTOW, C)
% LOADS  XDSM step 2. Q3D inviscid at n_max * MTOW^t, M_MO, H (guide Step 5).
% Output: LD.eta, LD.L (N/m), LD.M (Nm/m) along the span for EMWET
%   L = c*Cl*q,  M = c*MAC*Cm*q   (Tutorial 7 slide 25)
%call geomet5ry inpuits from geometry.m
% TODO

% Wing planform geometry 
%                x    y     z   chord(m)    twist angle (deg) 
AC.Wing.Geom = geo.Geom;    % load geometry defined in geometry.m


% Wing incidence angle (degree)
AC.Wing.inc  = C.i_w;       % Assign the constant wing incdence angle


% Airfoil coefficients input matrix
%                    | -> upper curve coeff.  <-|   | ->   lower curve coeff.  <-| 
Au = v.Au;           % Retrieve the wing coefficients
Al = v.Al;
AC.Wing.Airfoils = [Au Al;  % Assign wing shape to each section (constant)
    Au Al;
    Au Al];


AC.Wing.eta = [0; 
    C.y_kink/v.b; 
    1];  % Spanwise location of the airfoil sections

% Viscous vs inviscid
AC.Visc  = 0;              % 0 for inviscid and 1 for viscous analysis (3D therefore viscous)
AC.Aero.MaxIterIndex = 150;    %Maximum number of Iteration for the
%convergence of viscous calculation


% Flight Condition
M = C.M_MO;         % peak cruise flow conditions
H = v.H;
[rho, a, ~, mu, ~] = isa_atm(H);
V = M * a;
MAC = geo.MAC;
Re = rho * V * MAC / mu;
q = 0.5 * rho * V^2;

% Determine the required lift coefficient at the design load factor
nMax = C.n_max;
weight = MTOW * C.g;
C_L = nMax * weight / (q * geo.S);


AC.Aero.V     = V;            % flight speed (m/s)
AC.Aero.rho   = rho;         % air density  (kg/m3)
AC.Aero.alt   = H;             % flight altitude (m)
AC.Aero.Re    = Re;        % reynolds number (bqased on mean aerodynamic chord)
AC.Aero.M     = M;           % flight Mach number 
AC.Aero.CL    = C_L;          % lift coefficient - comment this line to run the code for given alpha%
%AC.Aero.Alpha = 2;             % angle of attack -  comment this line to run the code for given cl 


%% 

Res = Q3D_solver(AC);       % Run simulation

% Call important information
y = Res.Wing.Yst;      % Wing y poisition of each section
c = Res.Wing.chord;    % Chord at each section
cl = Res.Wing.cl;
cm = Res.Wing.cm_c4;


% Store information in LD (Not sure all is relevant but can always delete
% later)

LD.eta = y / v.b;
LD.L = c .* cl * q;
LD.M = c .* geo.MAC .* cm .* q;
LD.Res = Res; LD.V = V; LD.Re = Re;

end
