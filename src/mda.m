function out = mda(v, yt, C)
% MDA  Gauss-Seidel on y= [MTOW, W_fuel] 
% Output: out.geo, out.LD, out.W_str, out.AE, out.PF, out.y, out.nIt, out.err, out.converged

%tolereances set as per the part1 report
tol = 1e-6;
max_iter=30;


geo = geometry(v, C);% geometry does not depend on y so run once

%initialise
err = inf;  
it = 0;
while err > tol && it < max_iter
    it = it + 1;
    %from xdsm
    LD    = loads(v, geo, yt(1), C); % 2: Q3D loads
    W_str = structures(v, geo, LD, yt(1), yt(2), C);% 3: EMWET
    AE    = aerodynamics(v, geo, yt(1), yt(2), C);% 4: aerodynamics
    if ~AE.ok
        error("mda:aero", "Q3D viscous analysis failed");
    end
    PF    = performance(v, geo, AE, W_str, C);% 5: performance, get W_fuel MTOW

    y   = [PF.MTOW, PF.Wfuel];% new coupling values
    err = max(abs(y - yt)./abs(yt));%rel change
    yt  = y; %GaussSeidel update
end

%write output
out = struct("geo", geo, "LD", LD, "W_str", W_str, "AE", AE, "PF", PF, "y", y, "nIt", it, "err", err, "converged", err <= tol);


end
