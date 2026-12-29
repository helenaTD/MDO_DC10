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
% persistent X OUT yWarm
% if isempty(yWarm), yWarm = C.y0; end              % first MDA starts from the converged x0 values
% 
% % cache: this exact design already evaluated? return the stored result
% if ~isempty(X)
%     k = find(max(abs(X - xhat(:)'), [], 2) < 1e-12, 1);
%     if ~isempty(k), out = OUT{k}; return; end
% end
global CURITER
persistent X OUT xBase names
if isempty(CURITER), CURITER = 1; end

% variable names for the progress line (built once)
if isempty(names)
    names = cell(1, C.n_x);
    for i = 1:numel(C.idx.Au)
        names{C.idx.Au(i)} = sprintf('Au%d', i);
        names{C.idx.Al(i)} = sprintf('Al%d', i);
    end
    for f = {'b', 'c_kink', 'c_tip', 'H', 'M', 's_a', 's_f', 'LE'}
        names{C.idx.(f{1})} = f{1};
    end
end

x = xhat(:)';
if ~isempty(X)
    k = find(max(abs(X - x), [], 2) < 1e-12, 1);
    if ~isempty(k), out = OUT{k}; return; end
end

% what is this evaluation? A single-variable offset from the base point is a gradient step
if isempty(xBase)
    label = 'start point';  xBase = x;
else
    j = find(abs(x - xBase) > 1e-9);
    if numel(j) == 1
        label = sprintf('gradient %2d/%d %-6s', j, C.n_x, names{j});
    else
        label = 'line-search point';  xBase = x;
    end
end

t0 = tic;
v = unscale(xhat, C);
out.v = v; out.ok = false;
try
    MDA = mda(v, C.y0, C);
    if ~MDA.converged, error('mda:noconv', 'MDA did not converge'); end
    % yWarm = MDA.y;                                % warm start: next MDA starts from this one

    PF  = MDA.PF;
    geo = MDA.geo;
    out.f = PF.Wfuel / C.Wfuel0;                  % normalised with the initial design
    out.g = [(PF.V_fuel) / (C.f_tank * geo.V_tank) - 1;
        PF.MTOW / C.MTOW_ref - 1;
        (PF.WS) / C.WS_ref - 1];
    out.r  = MDA;
    out.ok = true;
    fprintf('[it %2d] %-26s f=%.4f  g=[%+.3f %+.3f %+.3f]  MDA: %d it, err %.1e  %.1f s\n', ...
        CURITER, label, out.f, out.g, MDA.nIt, MDA.err, toc(t0));
catch ME
    out.f = NaN;  out.g = NaN(3,1);  out.msg = ME.message;
    fprintf('[it %2d] %-26s FAILED: %s\n', CURITER, label, out.msg);
end

X(end+1,:) = xhat(:)';
OUT{end+1} = out;

end
