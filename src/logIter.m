function stop = logIter(xhat, ov, state, C)
% LOGITER  fmincon OutputFcn: logs f, g, x, first-order optimality, constraint violation
% and function count per ITERATION (not per evaluation) and saves results/history.mat
% every iteration (guide Step 12).
global HIST
stop = false;
if strcmp(state, 'iter')
    out = evalDesign(xhat, C);            

    HIST.iter(end+1)   = ov.iteration;          % (end+1) for scalar, (end+1, :) for vector
    HIST.f(end+1)      = ov.fval;
    HIST.g(end+1, :)   = out.g;
    HIST.x(end+1, :)   = xhat(:)';
    HIST.foo(end+1)    = ov.firstorderopt;
    HIST.cviol(end+1)  = ov.constrviolation;
    HIST.fevals(end+1) = ov.funccount;

    save(fullfile('results','history.mat'), 'HIST');
end
end
