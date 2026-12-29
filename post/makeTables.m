function makeTables(out_init, out_opt, HIST, C)
% MAKETABLES  Initial vs optimised tables for the Part 2 report (guide Step 12), printed as LaTeX.

ri = out_init.r;   ro = out_opt.r;
vi = out_init.v;   vo = out_opt.v;

% normalised design vectors (v.x is the PHYSICAL vector)
xi = (vi.x - C.lb) ./ (C.ub - C.lb);
xo = (vo.x - C.lb) ./ (C.ub - C.lb);

%% Design variables: one row per CST coefficient
act = cell(0,4);  nrm = cell(0,4);
for i = 1:numel(C.idx.Au)
    act(end+1,:) = {sprintf('$A_{u,%d}$', i), vi.Au(i), vo.Au(i), '%.4f'};
    nrm(end+1,:) = {sprintf('$A_{u,%d}$', i), xi(C.idx.Au(i)), xo(C.idx.Au(i)), '%.4f'};
end
for i = 1:numel(C.idx.Al)
    act(end+1,:) = {sprintf('$A_{l,%d}$', i), vi.Al(i), vo.Al(i), '%.4f'};
    nrm(end+1,:) = {sprintf('$A_{l,%d}$', i), xi(C.idx.Al(i)), xo(C.idx.Al(i)), '%.4f'};
end

design_variables_actual = [act; {
    '$b$ [m]',              vi.b,       vo.b,       '%.2f'
    '$c_{kink}$ [m]',       vi.c_kink,  vo.c_kink,  '%.2f'
    '$c_{tip}$ [m]',        vi.c_tip,   vo.c_tip,   '%.2f'
    '$H$ [m]',              vi.H,       vo.H,       '%.0f'
    '$M$ [-]',              vi.M,       vo.M,       '%.3f'
    '$s_a$ [-]',            vi.s_a,     vo.s_a,     '%.3f'
    '$s_f$ [-]',            vi.s_f,     vo.s_f,     '%.3f'
    '$\Lambda_{LE}$ [deg]', vi.LE,      vo.LE,      '%.1f'
    }];

design_variables_normalised = [nrm; {
    '$b$',            xi(C.idx.b),       xo(C.idx.b),       '%.4f'
    '$c_{kink}$',     xi(C.idx.c_kink),  xo(C.idx.c_kink),  '%.4f'
    '$c_{tip}$',      xi(C.idx.c_tip),   xo(C.idx.c_tip),   '%.4f'
    '$H$',            xi(C.idx.H),       xo(C.idx.H),       '%.4f'
    '$M$',            xi(C.idx.M),       xo(C.idx.M),       '%.4f'
    '$s_a$',          xi(C.idx.s_a),     xo(C.idx.s_a),     '%.4f'
    '$s_f$',          xi(C.idx.s_f),     xo(C.idx.s_f),     '%.4f'
    '$\Lambda_{LE}$', xi(C.idx.LE),      xo(C.idx.LE),      '%.4f'
    }];

%% Objective and constraints
objective_constraints = {
    '$f = W_{fuel}/W_{fuel,0}$ [-]',        out_init.f,    out_opt.f,    '%.4f'
    '$g_1$ (fuel volume) [-]',              out_init.g(1), out_opt.g(1), '%+.4f'
    '$g_2$ (MTOW) [-]',                     out_init.g(2), out_opt.g(2), '%+.4f'
    '$g_3$ (wing loading) [-]',             out_init.g(3), out_opt.g(3), '%+.4f'
    '$V_{fuel}$ [m$^3$]',                   ri.PF.V_fuel,  ro.PF.V_fuel, '%.1f'
    '$f_{tank} V_{tank}$ [m$^3$]',          C.f_tank*ri.geo.V_tank, C.f_tank*ro.geo.V_tank, '%.1f'
    '$W_{TO,max,ref}$ [kg]',                C.MTOW_ref,    C.MTOW_ref,   '%.0f'
    '$(W/S)_{ref}$ [kg/m$^2$]',             C.WS_ref,      C.WS_ref,     '%.1f'
    };

%% Performance and geometry
variables = {
    '$W_{fuel}$ [kg]',                      ri.PF.Wfuel,   ro.PF.Wfuel,   '%.0f'
    '$W_{TO,max}$ [kg]',                    ri.PF.MTOW,    ro.PF.MTOW,    '%.0f'
    '$W_{str,wing}$ [kg]',                  ri.W_str,      ro.W_str,      '%.0f'
    '$W_{A-W}$ [kg]',                       C.W_AW,        C.W_AW,        '%.0f'
    '$W_{CO_2}$ [kg]',                      ri.PF.CO2,     ro.PF.CO2,     '%.0f'
    '$V_{tank}$ [m$^3$]',                   ri.geo.V_tank, ro.geo.V_tank, '%.1f'
    '$V$ at design point [m/s]',            ri.AE.V,       ro.AE.V,       '%.1f'
    '$H$ at design point [m]',              vi.H,          vo.H,          '%.0f'
    '$M$ at design point [-]',              vi.M,          vo.M,          '%.3f'
    '$q$ at design point [Pa]',             ri.AE.q,       ro.AE.q,       '%.1f'
    '$Re$ at design point [-]',             ri.AE.Re,      ro.AE.Re,      '%.2e'
    '$C_T$ [1/s]',                          ri.PF.CT,      ro.PF.CT,      '%.3e'
    '$\eta$ [-]',                           ri.PF.eta,     ro.PF.eta,     '%.3f'
    '$C_L$ [-]',                            ri.AE.CL,      ro.AE.CL,      '%.4f'
    '$\alpha$ [deg]',                       ri.AE.alpha,   ro.AE.alpha,   '%.3f'
    '$C_{D,wing}$ [-]',                     ri.AE.CD,      ro.AE.CD,      '%.5f'
    '$C_{D,i}$ [-]',                        ri.AE.CDi,     ro.AE.CDi,     '%.5f'
    '$L/D$ [-]',                            ri.PF.LD,      ro.PF.LD,      '%.2f'
    '$D_{A-W}$ [N]',                        ri.PF.D_AW,    ro.PF.D_AW,    '%.0f'
    '$C_{D,A-W}$ [-]',                      ri.PF.CD_AW,   ro.PF.CD_AW,   '%.5f'
    '$S$ [m$^2$]',                          ri.geo.S,      ro.geo.S,      '%.2f'
    '$MAC$ [m]',                            ri.geo.MAC,    ro.geo.MAC,    '%.3f'
    '$W/S$ [kg/m$^2$]',                     ri.PF.WS,      ro.PF.WS,      '%.1f'
    '$AR$ [-]',                             ri.geo.AR,     ro.geo.AR,     '%.2f'
    '$c_r$ [m]',                            ri.geo.c_r,    ro.geo.c_r,    '%.2f'
    '$b_{out}$ [m]',                        ri.geo.b_out,  ro.geo.b_out,  '%.2f'
    '$\Lambda_{TE,out}$ [deg]',             ri.geo.TE_out, ro.geo.TE_out, '%.1f'
    };

%% Convergence (single value per row)
convergence = {
    'Total run time [s]',                   HIST.time,                      NaN, '%.1f'
    'Number of iterations [-]',             HIST.iter(end),                    NaN, '%.0f'
    'Function evaluations [-]',             HIST.fevals(end),                  NaN, '%.0f'
    'Average time per iteration [s]',       HIST.time/HIST.iter(end),       NaN, '%.1f'
    'First-order optimality [-]',           HIST.foo(end),                     NaN, '%.2e'
    'Maximum constraint violation [-]',     HIST.cviol(end),                   NaN, '%.2e'
    };

%% Print LaTeX tables
fprintf('\n%% ========================================\n');
fprintf('%% INITIAL VS OPTIMISED DESIGN RESULTS\n');
fprintf('%% ========================================\n\n');

printLatexTable(design_variables_actual, 'Actual design variables', 'tab:design_actual');
printLatexTable(design_variables_normalised, 'Normalised design variables', 'tab:design_normalised');
printLatexTable(objective_constraints, 'Objective and constraints', 'tab:objective_constraints');
printLatexTable(variables, 'Aircraft performance and geometric parameters', 'tab:performance');
printLatexTable(convergence, 'Model convergence and optimisation performance', 'tab:convergence', {'Quantity', 'Value'});
end

%% Local function to print LaTeX tables (placed after the closing end of makeTables)
function printLatexTable(rows, captionText, labelText, headers)
    if nargin < 4, headers = {'Variable', 'Initial', 'Optimised'}; end
    single = numel(headers) == 2;                    % one value column instead of two

    fprintf('\\begin{table}[H]\n\\centering\n\\renewcommand{\\arraystretch}{1.2}\n');
    if single, fprintf('\\begin{tabular}{lr}\n'); else, fprintf('\\begin{tabular}{lrr}\n'); end
    fprintf('\\hline\n');
    fprintf('\\textbf{%s}', headers{1});
    for h = 2:numel(headers), fprintf(' & \\textbf{%s}', headers{h}); end
    fprintf(' \\\\\n\\hline\n');

    for k = 1:size(rows, 1)
        fmt = rows{k,4};
        fprintf('%s & %s', rows{k,1}, fmtVal(rows{k,2}, fmt));
        if ~single, fprintf(' & %s', fmtVal(rows{k,3}, fmt)); end
        fprintf(' \\\\\n');
    end

    fprintf('\\hline\n\\end{tabular}\n');
    fprintf('\\caption{%s}\n\\label{%s}\n\\end{table}\n\n', captionText, labelText);
end

function s = fmtVal(val, fmt)
    if isnan(val), s = '--'; else, s = sprintf(fmt, val); end
end