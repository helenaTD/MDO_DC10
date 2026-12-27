function W_str = structures(v, geo, LD, MTOWt, Wfuelt, C)
% EMWET needs MTOW^t and ZFW in the .init file.
% Output W_str.W_str_wing
%call geomet5ry inpuits from geometry.m

name   = C.name; % so dc10.init, dc10.load, dc10.weight
afName = [name 'af']; % dc10af.dat

% 1.airfoil file 
writeAirfoilDat(v.Au, v.Al, afName);

% 2init file
ZFW   = MTOWt - Wfuelt; 
span  = 2*v.b; %EMWET needs the FULL span
eta_e = C.y_eng/v.b;  % engine position as y/(b/2)

fid = fopen([name '.init'], 'w'); %file write inputs from user manual specified
fprintf(fid, '%.8g %.8g\n', MTOWt, ZFW);                       
fprintf(fid, '%.8g\n', C.n_max);                               
fprintf(fid, '%.8g %.8g %d %d\n', geo.S, span, 3, 2);        
fprintf(fid, '%g %s\n', 0, afName);                            
fprintf(fid, '%g %s\n', 1, afName);                          
for i = 1:3 % root, kink, tip
    % chord, x_LE, y_LE, z_LE, front spar, rear spar (fractions of chord)
    fprintf(fid, '%.8g %.8g %.8g %.8g %.8g %.8g\n', ...
        geo.Geom(i,4), geo.Geom(i,1), geo.Geom(i,2), geo.Geom(i,3), v.s_f, v.s_a);
end

fprintf(fid, '%.8g %.8g\n', C.tank_start, C.tank_end);        
fprintf(fid, '%d\n', 1);                                       
fprintf(fid, '%.8g %.8g\n', eta_e, C.m_eng);                   
mat = sprintf('%.8g %.8g %.8g %.8g\n', C.E, C.rho_mat, C.sigma_t, C.sigma_c);
fprintf(fid, '%s', mat, mat, mat, mat);                        
fprintf(fid, '%.8g %.8g\n', C.panel_eff, C.rib_pitch);         
fprintf(fid, '%d\n', 0);% display option:0= quiet
fclose(fid);

% now .load file
eta = LD.eta(:);  L = LD.L(:);  M = LD.M(:);
if eta(1) > 0 % Q3D stations dont start at root,so extrapolate to eta=0
    eta = [0; eta];
    L   = [interp1(LD.eta(:), LD.L(:), 0, 'linear', 'extrap'); L];
    M   = [interp1(LD.eta(:), LD.M(:), 0, 'linear', 'extrap'); M];
end
if eta(end) < 1% and the load goes to zero at the tip
    eta = [eta; 1];  L = [L; 0];  M = [M; 0];
end
fid = fopen([name '.load'], 'w'); %write file
fprintf(fid, '%.6f %.6e %.6e\n', [eta L M]'); %as user manual,position, lift, pitcking moment
fclose(fid);

%RUN EMWET(delete the old output first, so a failed run is never read as a result)
wFile = [name '.weight'];
if exist(wFile, 'file'), delete(wFile); end
EMWET(name);

%Read the wing mass
fid  = fopen(wFile, 'r');
line = fgetl(fid);
fclose(fid);
W_str = str2double(strtrim(extractAfter(line, ')')));
end
