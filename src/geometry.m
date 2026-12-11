function geo = geometry(v, C)
% GEOMETRY  Planform, derived quantities and tank volume. 
% Output: geo.c_r, geo.c_tip, geo.b_out, geo.S, geo.MAC, geo.AR, geo.TE_out,
%         geo.Geom (3x5 [x y z chord twist] for Q3D), geo.V_tank, airfoil coordinates

%turns the design variables into everything the disciplines and constraints need

%planform
geo.c_r = v.c_kink + C.y_kink * (tand(v.LE)-tand(C.TE_in));
geo.b_out = v.b - C.y_kink;
geo.S = (geo.c_r + v.c_kink)* C-y_kink + (v.c_kink + v.c_tip) * geo.b_out ;
geo.TE_out = atand(tand(v.LE) - (v.c_kink - v.c_tip)/geo.b_out);

assert(v.c_tip < v.c_kink && v.c_kink < c_r && v.b > C.y_kink, ...
    'geometry invalid planform (need c_tip < c_kink < c_r and b > y_kink)');

%both wings




%MAC of one trapezoid



%section table for Q3D format
%airfoil


%tank volume
end
