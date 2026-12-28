function makePlots(out_init, out_opt, HIST, C)
% MAKEPLOTS  Part 2 figures (guide Step 12), saved as vector PDF with
% exportgraphics(gcf, 'results/<name>.pdf', 'ContentType', 'vector'):
% c*Cl cruise + critical, c*Cd (induced vs profile+wave), airfoil, planform, isometric,
% objective history, constraint history with feasibility band.

% TODO


%%% Lift distribution design point
% Retrieve lift distribution information
cl_opt = out_opt.r.AE.Res.Wing.cl;
cl_init = out_init.r.AE.Res.Wing.cl;
y_opt = out_opt.r.AE.Res.Wing.Yst;
y_init = out_init.r.AE.Res.Wing.Yst;

% Mirror across line of symetry
y_opt_full  = [-flipud(y_opt);  y_opt];
cl_opt_full = [ flipud(cl_opt); cl_opt];
y_init_full  = [-flipud(y_init);  y_init];
cl_init_full = [ flipud(cl_init); cl_init];

% Plot the lift distributions
figure; hold on; grid on
plot(y_init_full, cl_init_full, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Initial');
plot(y_opt_full,  cl_opt_full,  'r--',  'LineWidth', 1.5, 'DisplayName', 'Optimised');
xline(0, ':', 'Color', [0.5 0.5 0.5], 'HandleVisibility', 'off');   % centreline
xlabel('y  [m]'); ylabel('c_l  [-]');
legend('Location', 'best');
exportgraphics(gcf, 'results/cl_distribution_design_point.pdf', 'Resolution', 300);

%%% Drag distribution design point
% Retrieve drag distribution information
cdi_opt = out_opt.r.AE.Res.Wing.cdi;
cdi_init = out_init.r.AE.Res.Wing.cdi;
Cd_opt = out_opt.r.AE.Res.Section.Cd;
Cd_init = out_init.r.AE.Res.Section.Cd;
Y_opt = out_opt.r.AE.Res.Section.Y;
Y_init = out_init.r.AE.Res.Section.Y;

% Mirror across line of symetry
cdi_opt_full = [ flipud(cdi_opt); cdi_opt];
cdi_init_full = [ flipud(cdi_init); cdi_init];
Cd_opt_full = [ flipud(Cd_opt); Cd_opt];
Cd_init_full = [ flipud(Cd_init); Cd_init];
Y_opt_full  = [-flipud(Y_opt);  Y_opt];
Y_init_full  = [-flipud(Y_init);  Y_init];

% Plot the lift distributions
figure; hold on; grid on
plot(y_init_full, cdi_init_full, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Initial Induced');
plot(y_opt_full,  cdi_opt_full,  'b--',  'LineWidth', 1.5, 'DisplayName', 'Optimised Induced');
plot(Y_opt_full, Cd_opt_full, 'r:', 'LineWidth', 1.5, 'DisplayName', 'Optimised Profile');
plot(Y_init_full, Cd_init_full, 'y-.', 'LineWidth', 1.5, 'DisplayName', 'Initial Profile')
xline(0, ':', 'Color', [0.5 0.5 0.5], 'HandleVisibility', 'off');   % centreline
xlabel('y  [m]'); ylabel('c_l  [-]');
legend('Location', 'best');
exportgraphics(gcf, 'results/cd_distribution_design_point.pdf', 'Resolution', 300);

%%% Lift distribution critical point
cl_opt = out_opt.r.LD.Res.Wing.cl;
cl_init = out_init.r.LD.Res.Wing.cl;
y_opt = out_opt.r.LD.Res.Wing.Yst;
y_init = out_init.r.LD.Res.Wing.Yst;

% Mirror across line of symetry
y_opt_full  = [-flipud(y_opt);  y_opt];
cl_opt_full = [ flipud(cl_opt); cl_opt];
y_init_full  = [-flipud(y_init);  y_init];
cl_init_full = [ flipud(cl_init); cl_init];

% Plotting
figure; hold on; grid on
plot(y_init_full, cl_init_full, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Initial');
plot(y_opt_full,  cl_opt_full,  'r--',  'LineWidth', 1.5, 'DisplayName', 'Optimised');
xline(0, ':', 'Color', [0.5 0.5 0.5], 'HandleVisibility', 'off');   % centreline
xlabel('y  [m]'); ylabel('c_l  [-]');
legend('Location', 'best');
exportgraphics(gcf, 'results/cl_distribution_critical_point.pdf', 'Resolution', 300);

%%% Wing Airfoil
% Retrieve airfoil data
airfoilOpt_upper = out_opt.r.geo.Xu;
airfoilOpt_lower = out_opt.r.geo.Xl;
airfoilInit_upper = out_init.r.geo.Xu;
airfoilInit_lower = out_init.r.geo.Xl;

figure; hold on; grid on
plot(airfoilInit_upper(:,1), airfoilInit_upper(:,2), 'b-', 'DisplayName', 'Inital');
plot(airfoilInit_lower(:,1), airfoilInit_lower(:,2), 'b-', 'HandleVisibility', 'off');
plot(airfoilOpt_upper(:,1), airfoilOpt_upper(:,2), 'r-', 'DisplayName', 'Optimised');
plot(airfoilOpt_lower(:,1), airfoilOpt_lower(:,2), 'r-', 'HandleVisibility', 'off');
xlabel('x  [m]'); ylabel('z  [m]'); legend('Location', 'best');
exportgraphics(gcf, 'results/airfoil.pdf', 'Resolution', 300);

%%% Wing planform
y_kink = C.y_kink;
TE_in = C.TE_in;

Cr_opt = out_opt.r.geo.c_r;
bout_opt = out_opt.r.geo.b_out;
TEout_opt = out_opt.r.geo.TE_out;
ckink_opt = out_opt.v.c_kink;
ctip_opt = out_opt.v.c_tip;
LE_opt = out_opt.v.LE;

Cr_init = out_init.r.geo.c_r;
bout_init = out_init.r.geo.b_out;
TEout_init = out_init.r.geo.TE_out;
ckink_init = out_init.v.c_kink;
ctip_init = out_init.v.c_tip;
LE_init = out_init.v.LE;

full = true;                          % true: both wings, false: half wing

%% Plot
figure; hold on; grid on
set(gca, 'YDir', 'reverse')           % leading edge at the top
h1 = plotPlanform(y_kink, Cr_init, ckink_init, ctip_init, bout_init, LE_init, 'r', full);
h2 = plotPlanform(y_kink, Cr_opt,  ckink_opt,  ctip_opt,  bout_opt,  LE_opt,  'b', full);
axis equal
xlabel('y  [m]'); ylabel('x  [m]');
legend([h1 h2], {'Initial', 'Optimised'}, 'Location', 'best');
exportgraphics(gcf, 'results/planform.pdf');

%%% Isometric view (Not sure if this is possible on MATLAB)

%%% Convergence history
n = HIST.iter;
foo = HIST.foo;
cviol_fuel_volume = HIST.g(:,1);
cviol_MTOW = HIST.g(:,2);
cviol_wing_loading = HIST.g(:,3);

figure; hold on; grid on
semilogy(n, foo, 'b-', 'LineWidth', 1.5, 'DisplayName', 'First-Order Oprimality');
xlabel('Iteration'); ylabel('Value (logarithmic scale)');
legend('Location', 'best');
exportgraphics(gcf, 'results/Convergence_History.pdf', 'Resolution', 300);

semilogy(n,  cviol_fuel_volume,  'b-',  'LineWidth', 1.5, 'DisplayName', 'Fuel Volume Violation');
semilogy(n,  cviol_MTOW,  'r-',  'LineWidth', 1.5, 'DisplayName', 'MTOW Violation');
semilogy(n,  cviol_wing_loading,  'g-',  'LineWidth', 1.5, 'DisplayName', 'Wing Loading Violation');
xlabel('Iteration'); ylabel('Value (logarithmic scale)');
legend('Location', 'best');
exportgraphics(gcf, 'results/Constraint_Violation_History.pdf', 'Resolution', 300);

%% Local function (keep at the end of the script) (made with claude.AI)
function h = plotPlanform(y_kink, c_r, c_kink, c_tip, b_out, LE, col, full)
    b  = y_kink + b_out;                          % semi-span
    tL = tand(LE);

    % Corner points [y x], x measured downstream from the root leading edge
    P_LE = [0      0;
            y_kink y_kink*tL;
            b      b*tL];
    P_TE = [0      c_r;
            y_kink y_kink*tL + c_kink;
            b      b*tL + c_tip];

    outline = [P_LE; flipud(P_TE); P_LE(1,:)];    % closed half wing
    if full
        mirrored = [-outline(:,1), outline(:,2)]; % left wing
        outline  = [outline; nan nan; mirrored];  % NaN row lifts the pen between the two
    end
    h = plot(outline(:,1), outline(:,2), '-', 'Color', col, 'LineWidth', 1.8);
end

end
