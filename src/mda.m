function out = mda(v, yt, C)
% MDA  Gauss-Seidel on y= [MTOW, W_fuel] 
% Output: out.geo, out.LD, out.W_str, out.AE, out.PF, out.y, out.nIt, out.err, out.converged

%tolereances set as per the part1 report
tol = 1e-2;
max_iter=30;


geo = geometry(v, C);% geometry does not depend on y so run once

%initialise
err = inf;  
it = 0;
AE0 = [];
while err > tol && it < max_iter
    it = it + 1;
    %from xdsm
    LD    = loads(v, geo, yt(1), C); % 2: Q3D loads
    W_str = structures(v, geo, LD, yt(1), yt(2), C);% 3: EMWET
    if isempty(AE0)
        AE0   = aerodynamics(v, geo, yt(1), yt(2), C);% 4: aerodynamics
        AE = AE0;
    else
       % 4: rescale the drag of that run to the new required lift coefficient
        CL   = sqrt(yt(1)*(yt(1) - yt(2))) * C.g / (AE0.q * geo.S);
        CDi0 = AE0.CDi;
        if ~(CDi0 > 0 && CDi0 < AE0.CD)                       % sanity check on the drag split
            error('mda:aero', 'CDi split not valid, check AE.CDi');
        end
        AE    = AE0;
        AE.CL = CL;
        AE.CD = (AE0.CD - CDi0) + CDi0/AE0.CL^2 * CL^2;       % profile part constant, induced scales with CL^2
    end
    PF    = performance(v, geo, AE, W_str, C);% 5: performance, get W_fuel MTOW

    y   = [PF.MTOW, PF.Wfuel];% new coupling values
    err = max(abs(y - yt)./abs(yt));%rel change
    yt  = y; %GaussSeidel update
end

%write output
out = struct("geo", geo, "LD", LD, "W_str", W_str, "AE", AE, "PF", PF, "y", y, "nIt", it, "err", err, "converged", err <= tol);

end