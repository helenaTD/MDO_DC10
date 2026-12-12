function geo = geometry(v, C)
% GEOMETRY  Planform, derived quantities and tank volume. 
% Output: geo.c_r, geo.b_out, geo.S, geo.MAC, geo.AR, geo.TE_out,
%         geo.Geom (for Q3D), geo.V_tank, airfoil coordinates

%turns the design variables into everything the disciplines and constraints need

%planform
geo.c_r = v.c_kink + C.y_kink * (tand(v.LE)-tand(C.TE_in));
geo.b_out = v.b - C.y_kink;
geo.S = (geo.c_r + v.c_kink)* C.y_kink + (v.c_kink + v.c_tip) * geo.b_out ;
geo.TE_out = atand(tand(v.LE) - (v.c_kink - v.c_tip)/geo.b_out);

assert(v.c_tip < v.c_kink && v.c_kink < geo.c_r && v.b > C.y_kink, "geometry invalid for planform, check chord values");

%both wings
geo.span = 2 *v.b;
geo.AR = (geo.span)^2 / geo.S;

%MAC 
lambda_traps = [v.c_kink /geo.c_r, v.c_tip / v.c_kink];  %taper ratio trapezoid 1, trapezoid2
geo.MAC_trap = @(lambda, c_r) 2/3 * c_r * (1 + lambda + lambda^2)/ (1+lambda) ;  %MAC of one trapezoid, standard formula


S1 = (geo.c_r + v.c_kink)*C.y_kink;
S2 = (v.c_kink + v.c_tip)*geo.b_out;
geo.MAC = (S1* geo.MAC_trap(lambda_traps(1), geo.c_r) + S2*geo.MAC_trap(lambda_traps(2), v.c_kink)) /(S1+S2); %whole wing MAC,area-weighted average of the two trapezoid MACs


%section table for Q3D format :[xLE y z chord twist] for root kink adn tip
y = [0; C.y_kink; v.b]; %rows of tab
geo.Geom = [y*tand(v.LE), y, y*tand(C.dihedral), [geo.c_r; v.c_kink; v.c_tip], [0; C.eps_kink; C.eps_tip]];

%airfoil: thickness and unit-chord wingbox area betweenspars
xs = linspace(0,1,401)'; %column of points for D2 airfoil
[geo.Xu, geo.Xl] = D_airfoil2(v.Au, v.Al, xs);
dz = geo.Xu(:,2) - geo.Xl(:,2);
geo.tc = max(dz); %max thickness of airfoil



xb = linspace(v.s_f, v.s_a, 200)';  %points in between spars
[Xub, Xlb] = D_airfoil2(v.Au, v.Al, xb);
dz=  Xub(:,2) - Xlb(:,2);
geo.Abox_bar = trapz(xb, dz);   %int over airfoil get area unit cord box



%tank volume
y_end_tank = v.b * C.tank_end ;
yt = linspace(0, y_end_tank, 400);
ct = interp1([0, C.y_kink, v.b], [geo.c_r, v.c_kink, v.c_tip], yt); %chord known at the 3 points

A_box =Abox_bar * ct.^2;   %report:Ab(y) = A¯b c(y)^2, used .^for per element square


geo.V_1tank = trapz(yt, A_box);  %only on one wing
geo.V_tank = 2* geo.V_1tank; %volume both wings tank

end
