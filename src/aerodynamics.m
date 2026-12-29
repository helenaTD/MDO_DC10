function AE = aerodynamics(v, geo, MTOW, Wfuel, C)
% AERODYNAMICS  XDSM step 4. Q3D viscous at cruise (guide Step 7).
%   W_des = sqrt(MTOW^t (MTOW^t - W_fuel^t)),  C_L = W_des g / (q S)
% Output: AE.CL, AE.CD (wing), AE.CDi, AE.alpha, AE.q, AE.V, AE.Re, AE.ok, AE.Res
%call geomet5ry inpuits from geometry.m
% TODO by Martijn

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
AC.Visc  = 1;              % 0 for inviscid and 1 for viscous analysis (3D therefore viscous)
AC.Aero.MaxIterIndex = C.q3d_iter;
% if isfield(C, 'q3d_iter'), AC.Aero.MaxIterIndex = C.q3d_iter; end
%convergence of viscous calculation


% Flight Condition
M = v.M;         % Retrieve cruise flow conditions
H = v.H;
[rho, a, ~, mu, ~] = isa_atm(H);
V = M * a;
MAC = geo.MAC;
Re = rho * V * MAC / mu;
q = 0.5 * rho * V^2;

W_des = sqrt(MTOW * (MTOW - Wfuel));    % Determine Required CL for cruise weight
C_L = W_des * C.g / (q * geo.S);

AC.Aero.V     = V;            % flight speed (m/s)
AC.Aero.rho   = rho;         % air density  (kg/m3)
AC.Aero.alt   = H;             % flight altitude (m)
AC.Aero.Re    = Re;        % reynolds number (bqased on mean aerodynamic chord)
AC.Aero.M     = M;           % flight Mach number 
AC.Aero.CL    = C_L;          % lift coefficient - comment this line to run the code for given alpha%
%AC.Aero.Alpha = 2;             % angle of attack -  comment this line to run the code for given cl 


%% 

Res = Q3D_solver(AC);       % Run simulation

% Store information in AE (Not sure all is relevant but can always delete
% later)
AE.CL = Res.CLwing;     % XDSM output
AE.CD = Res.CDwing;     % XDSM output
%AE.CDi = Res.Wing.cdi;
AE.CDi =2*trapz(Res.Wing.Yst, Res.Wing.chord.*Res.Wing.cdi)/geo.S;
AE.Re  = Re;
AE.alpha = Res.Alpha;
AE.V = V;
AE.q = q;
AE.Res = Res;

end
