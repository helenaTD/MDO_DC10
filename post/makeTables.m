function makeTables(out_init, out_opt, C)
% MAKETABLES  Initial vs optimised table for the Part 2 report (guide Step 12):
% f, x, g (normalised + actual), weights, V_fuel, V_tank, flight condition, C_T, eta,
% C_L, alpha, C_D,wing, C_Di, L/D, D_A-W, C_D,A-W, W_A-W, S, MAC, W/S, AR, planform.

% TODO
%% Rows: {label (LaTeX), initial value, optimised value, format}
ri = out_init.r;   ro = out_opt.r;
vi = out_init.v;   vo = out_opt.v;

design_variables_actual = {
    '$A_u$',                     vi.Au,       vo.Au,       '%.2f'
    '$A_l$',                     vi.Al,       vo.Al,       '%.2f'
    '$b$ [m]',                  vi.b,        vo.b,        '%.2f'
    '$c_{kink}$ [m]',           vi.c_kink,   vo.c_kink,   '%.2f'
    '$c_{tip}$ [m]',            vi.c_tip,    vo.c_tip,    '%.2f'
    '$H$ [m]',                  vi.H,        vo.H,        '%.0f'
    '$M$ [-]',                  vi.M,        vo.M,        '%.3f'
    '$s_a$ [-]',                vi.s_a,      vo.s_a,      '%.3f'
    '$s_f$ [-]',                vi.s_f,      vo.s_f,      '%.3f'    
    '$\Lambda_{LE}$ [deg]',     vi.LE,       vo.LE,       '%.1f'
    };

design_variables_normalised = {
    '$A_u$',                     vi.x(1,1:6),       vo.x(1,1:6),       '%.4f'
    '$A_l$',                     vi.x(1,7:12),       vo.x(1,7:12),       '%.2f'
    '$b$ [m]',                  vi.x(1,13),     vo.x(1,13),        '%.4f'
    '$c_{kink}$ [m]',           vi.x(1,14),   vo.x(1,14),   '%.4f'
    '$c_{tip}$ [m]',            vi.x(1,15),    vo.x(1,15),    '%.4f'
    '$H$ [m]',                  vi.x(1,16),        vo.x(1,16),        '%.4f'
    '$M$ [-]',                  vi.x(1,17),        vo.x(1,17),        '%.4f'
    '$s_a$ [-]',                vi.x(1,18),      vo.x(1,18),      '%.4f'
    '$s_f$ [-]',                vi.x(1,19),      vo.x(1,19),      '%.4f'    
    '$\Lambda_{LE}$ [deg]',     vi.x(1,20),       vo.x(1,20),       '%.4f'
    };

variables = {
    '$W_{fuel}$ [kg]',          ri.PF.Wfuel, ro.PF.Wfuel, '%.0f'    
    '$W_{TO_max}$ [kg]',        ri.PF.MTOW,  ro.PF.MTOW,  '%.0f'
    '$W_{str_wing}$ [kg]',       ri.W_str,    ro.W_str,     '%.0f'
    '$W_{CO2} [kg]$',            ri.PF.C02,   ro.PF.CO2,   '%.0f'
    '$V_fuel$ [m^3]',            ri.PF.V_fuel, ro.PF.V_fuel, '%.0f'
    '$V_{tank}$ [m$^3$]',       ri.geo.V_tank, ro.geo.V_tank, '%.0f'
    '$V @ Design Point$ [m/s]'   ri.AE.V,     ro.AE.V,       '%.1f'
    '$h @ Design Point$ [m]',      vi.H,        ro.H,           '%.0f'
    '$M @ Design Point $ [-] ',   vi.M,        vo.M,        '%.3f'
    '$q @ Design Point$ [Pa]',   ri.AE.q,     ro.AE.q,       '%.1f'
    '$Re @ Design Point$ [-]',   ri.AE.Re,     ro.AE.Re,       '%.1f'
    '$C_T  @ Design Point$ [-]',  ri.PF.CT,     ro.PF.CT,     '%.4f'
    '$\eta  @ Design Point$ [-]',  ri.PF.eta,    ro.PF.eta,    '%.3f'
    '$C_L @ Design Point$ [-]',    ri.AE.CL,     ro.AE.CL,     '%.3f'
    '$\alpha @ Design Point$',     ri.AE.alpha,   ro.AE.alpha,   '%.3f'
    '$C_D @ Design Point$ [-]',    ri.AE.CD,     ro.AE.CD,     '%.3f'
    '$C_{Di} @ Design Point$ [-]', ri.AE.CDi,     ro.AE.CDi,   '%.3f'
    '$C_L / C_D @ Design Point$',  ri.PF.LD,    ro.PF.LD,        '%.2f'
    '$D_{A-W} @ Design Point$',    ri.PF.D_AW,  ro.PF.D_AW,      '%.0f'
    '$C_{D,A-W} @ Design Point$',  ri.PF.CD_AW, ro.PF.CD_AW, '%.4f'
    '$W_{A-W}$',                   C.W_AW,      C.W_AW,      '%.0f'
    '$S$ [m$^2$]',                 ri.geo.S,    ro.geo.S,    '%.2f'
    '$MAC [m]$',                   ri.geo.MAC,  ro.geo.MAC,   '%.3f'
    '$W/S (wing loading)$ [kg/m$^2$]', ri.PF.WS, ro.PF.WS,   '%.1f'
    '$AR$ [-]',                    ri.geo.AR,   ro.geo.AR,   '%.2f'

    };

convergence = {
    'Time elpased [s]',    HIST.elapsed, 0, '%.1f'
    'Number of Iterations', HIST.iter(end), 0, '%.0f'
    'g_1',   HIST.g(1,end), 0, '%.0f'
    'g_2',   HIST.g(2,end), 0, '%.0f'
    'g_3',   HIST.g(3,end), 0, '%.0f'
    'Average time per iteration', HIST.elapsed/HIST.iter(end), 0, '%.1f'
    'Achieved first-order optimality', HIST.foo(end), 0, '%.5f'
    };

%% Print LaTeX tables (written by chatgpt)

fprintf('\n%% ========================================\n');
fprintf('%% INITIAL VS OPTIMISED DESIGN RESULTS\n');
fprintf('%% ========================================\n\n');

% Table 1: Actual design variables
printLatexTable(design_variables_actual, ...
    'Actual design variables', ...
    'tab:design_actual');

% Table 2: Normalised design variables
printLatexTable(design_variables_normalised, ...
    'Normalised design variables', ...
    'tab:design_normalised');

% Table 3: Performance and geometry parameters
printLatexTable(variables, ...
    'Aircraft performance and geometric parameters', ...
    'tab:performance');

printLatexTable(convergence, ...
    'Model Convergence, Oprimisation Settings, and Performance', ...
    'tab:convergance');


%% Local function to print LaTeX tables
function printLatexTable(rows, captionText, labelText)

    fprintf('\\begin{table}[H]\n');
    fprintf('\\centering\n');
    fprintf('\\renewcommand{\\arraystretch}{1.2}\n');
    fprintf('\\begin{tabular}{lrr}\n');
    fprintf('\\hline\n');

    fprintf('\\textbf{Variable} & ');
    fprintf('\\textbf{Initial} & ');
    fprintf('\\textbf{Optimised} \\\\\n');

    fprintf('\\hline\n');

    for k = 1:size(rows,1)

        fmt = rows{k,4};

        fprintf('%s & ', rows{k,1});
        fprintf([fmt ' & ' fmt ' \\\\\n'], ...
            rows{k,2}, rows{k,3});

    end

    fprintf('\\hline\n');
    fprintf('\\end{tabular}\n');

    fprintf('\\caption{%s}\n', captionText);
    fprintf('\\label{%s}\n', labelText);

    fprintf('\\end{table}\n\n');

end
