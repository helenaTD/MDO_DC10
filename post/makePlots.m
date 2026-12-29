function makePlots(out_init, out_opt, HIST, C)
% MAKEPLOTS  Part 2 figures (guide Step 12), saved as vector PDF with
% exportgraphics(gcf, 'results/<name>.pdf', 'ContentType', 'vector'):
% c*Cl cruise + critical, c*Cd (induced vs profile+wave), airfoil, planform, isometric,
% objective history, constraint history with feasibility band.

% TODO
s = settings;
s.matlab.appearance.figure.GraphicsTheme.TemporaryValue = "light";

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
plot(y_init_full, cl_init_full, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Initial');
plot(y_opt_full,  cl_opt_full,  'b--',  'LineWidth', 1.5, 'DisplayName', 'Optimised');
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
Y_opt = out_opt.r.AE.Res.Section.Y(:);
Y_init = out_init.r.AE.Res.Section.Y(:);

% Mirror across line of symetry
cdi_opt_full = [ flipud(cdi_opt); cdi_opt];
cdi_init_full = [ flipud(cdi_init); cdi_init];
Cd_opt_full = [ flipud(Cd_opt); Cd_opt];
Cd_init_full = [ flipud(Cd_init); Cd_init];
Y_opt_full  = [-flipud(Y_opt);  Y_opt];
Y_init_full  = [-flipud(Y_init);  Y_init];

% Plot the lift distributions
figure; hold on; grid on
plot(y_init_full, cdi_init_full, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Initial Induced');
plot(y_opt_full,  cdi_opt_full,  'b--',  'LineWidth', 1.5, 'DisplayName', 'Optimised Induced');
plot(Y_init_full, Cd_init_full, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Initial Profile');
plot(Y_opt_full, Cd_opt_full, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Optimised Profile');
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
plot(y_init_full, cl_init_full, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Initial');
plot(y_opt_full,  cl_opt_full,  'b--',  'LineWidth', 1.5, 'DisplayName', 'Optimised');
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
plot(airfoilInit_upper(:,1), airfoilInit_upper(:,2), 'r-', 'DisplayName', 'Inital');
plot(airfoilInit_lower(:,1), airfoilInit_lower(:,2), 'r-', 'HandleVisibility', 'off');
plot(airfoilOpt_upper(:,1), airfoilOpt_upper(:,2), 'b-', 'DisplayName', 'Optimised');
plot(airfoilOpt_lower(:,1), airfoilOpt_lower(:,2), 'b-', 'HandleVisibility', 'off');
axis equal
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

%%% Isometric view (made with claude.ai)
figure; hold on; grid on
h1 = drawWing(out_init.r.geo, C, [0.85 0.15 0.15]);
h2 = drawWing(out_opt.r.geo,  C, [0.10 0.30 0.85]);
set(gca, 'XDir', 'reverse')           % nose towards the front of the view
view(-35, 25)                         % azimuth, elevation: change to taste
xlabel('x  [m]'); ylabel('y  [m]'); zlabel('z  [m]');
axis equal
legend([h1 h2], {'Initial', 'Optimised'}, 'Location', 'best');
camlight headlight; lighting gouraud
exportgraphics(gcf, 'results/isometric.pdf', 'ContentType', 'vector');

%%% Convergence history
n = HIST.iter(:);

% Objective
figure; plot(n, HIST.f, 'o-', 'LineWidth', 1.5); grid on
xlabel('Iteration'); ylabel('f = W_{fuel}/W_{fuel,0}  [-]');
exportgraphics(gcf, 'results/Objective_History.pdf', 'ContentType', 'vector');

% First-order optimality
figure; semilogy(n, HIST.foo, 'o-', 'LineWidth', 1.5); grid on
xlabel('Iteration'); ylabel('First-order optimality');
exportgraphics(gcf, 'results/Optimality_History.pdf', 'ContentType', 'vector');

% Constraints with feasibility band (feasible when g <= 0)
figure; hold on; grid on


plot(n, HIST.g(1,:), 'r-', 'LineWidth', 1.5, 'DisplayName', 'g_1 fuel volume');
plot(n, HIST.g(2,:), 'g-', 'LineWidth', 1.5, 'DisplayName', 'g_2 MTOW');
plot(n, HIST.g(3,:), 'b-', 'LineWidth', 1.5, 'DisplayName', 'g_3 wing loading');
%yline(0, 'k--', 'HandleVisibility', 'off');
%ylim([ylo yhi]); 
xlabel('Iteration'); ylabel('g_i  [-]');
legend('Location', 'best');
exportgraphics(gcf, 'results/Constraint_History.pdf', 'ContentType', 'vector');

% Isometric function (made with claude.ai)
function h = drawWing(geo, C, col)
    G  = geo.Geom;                    % rows: root, kink, tip. Columns: xLE y z chord twist
    nS = size(G, 1);
    nP = size(geo.Xu, 1);
    [Xu, Yu, Zu, Xl, Yl, Zl] = deal(zeros(nS, nP));

    for k = 1:nS
        th = G(k,5) + C.i_w;          % local incidence = twist + root incidence [deg]
        c  = G(k,4);
        xu = geo.Xu(:,1)';  zu = geo.Xu(:,2)';
        xl = geo.Xl(:,1)';  zl = geo.Xl(:,2)';

        % Scale by chord, rotate about the leading edge (nose up = positive), then translate
        Xu(k,:) = G(k,1) + c*( xu*cosd(th) + zu*sind(th));
        Zu(k,:) = G(k,3) + c*(-xu*sind(th) + zu*cosd(th));
        Xl(k,:) = G(k,1) + c*( xl*cosd(th) + zl*sind(th));
        Zl(k,:) = G(k,3) + c*(-xl*sind(th) + zl*cosd(th));
        Yu(k,:) = G(k,2);   Yl(k,:) = G(k,2);
    end

    for s = [1 -1]                    % right wing, then mirrored left wing
        hs = surf(Xu, s*Yu, Zu, 'FaceColor', col, 'EdgeColor', 'none', 'FaceAlpha', 0.6);
        surf(Xl, s*Yl, Zl, 'FaceColor', col, 'EdgeColor', 'none', 'FaceAlpha', 0.6);
        for k = 1:nS                  % outline of each section (root, kink, tip)
            plot3([Xu(k,:) fliplr(Xl(k,:))], s*[Yu(k,:) fliplr(Yl(k,:))], ...
                  [Zu(k,:) fliplr(Zl(k,:))], 'Color', col, 'LineWidth', 1);
        end
        if s == 1, h = hs; end        % handle for the legend
    end
end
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
