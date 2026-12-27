function writeAirfoilDat(Au, Al, name)
% CST coeffs. to <name>.dat for EMWET
% Point order: TE -> upper -> LE -> lower -> TE. Uses D_airfoil2 from Tutorial 2

x = (1 - cos(linspace(0, pi, 61)'))/2; % cosine spacing, x(1)=0,
x(end)=1
[Xu, Xl] = D_airfoil2(Au, Al, x);
up = flipud(Xu); %1-> 0 over the upper
surface
low = Xl(2:end,:); %0-> 1 over the lower
surface, LE not repeated
fid = fopen([name ".dat"], "wt");
fprintf(fid, "%.6f %.6f\n", [up; low]');
fclose(fid);

end
