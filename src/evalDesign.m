function out = evalDesign(xhat, C)
% EVALDESIGN  Runs the MDA once per xhat (cache), computes f and g (guide Step 11).
%   f  = W_fuel / W_fuel,0                              (report Eq. 17)
%   g1 = W_fuel/rho_fuel / (f_tank V_tank) - 1          (Eq. 18)
%   g2 = MTOW / MTOW_ref - 1                            (Eq. 19)
%   g3 = (MTOW/S) / (MTOW/S)_ref - 1                    (Eq. 20)
% Failed designs return NaN (FunValCheck off) and store the error message.


% v = unscale(xhat, C);
% MDA = mda(v, C.y0, C);  
% PF = MDA.PF;
% geo = MDA.geo;
% f = PF.Wfuel / C.Wfuel0;% normalised with the initial design
% g1 = (PF.Wfuel / C.rho_fuel) / (C.f_tank * geo.V_tank) - 1;
% g2 = PF.MTOW / C.MTOW_ref - 1;
% g3 = (PF.MTOW / geo.S) / C.WS_ref - 1;    %C.S_ref does not exist yet
% out = struct('f', f, 'g', [g1; g2; g3], 'r', MDA, 'v', v);

%IT WAS TAKING TOO LONG CLAUDE SUID TO USE TRY CACHE TO REDUCE RUN TIME BY
%A LOT
persistent X OUT yWarm
if isempty(yWarm), yWarm = C.y0; end              % first MDA starts from the converged x0 values

% cache: this exact design already evaluated? return the stored result
if ~isempty(X)
    k = find(max(abs(X - xhat(:)'), [], 2) < 1e-12, 1);
    if ~isempty(k), out = OUT{k}; return; end
end

v = unscale(xhat, C);
out.v = v;
try
    MDA = mda(v, yWarm, C);
    if ~MDA.converged, error('mda:noconv', 'MDA did not converge'); end
    yWarm = MDA.y;                                % warm start: next MDA starts from this one

    PF  = MDA.PF;
    geo = MDA.geo;
    out.f = PF.Wfuel / C.Wfuel0;                  % normalised with the initial design
    out.g = [(PF.Wfuel / C.rho_fuel) / (C.f_tank * geo.V_tank) - 1;
        PF.MTOW / C.MTOW_ref - 1;
        (PF.MTOW / geo.S) / C.WS_ref - 1];
    out.r  = MDA;
    out.ok = true;
catch ME
    out.f = NaN;  out.g = NaN(3,1);  out.ok = false;  out.msg = ME.message;
    fprintf('evalDesign failed: %s\n', ME.message);
end

X(end+1,:) = xhat(:)';
OUT{end+1} = out;

end
