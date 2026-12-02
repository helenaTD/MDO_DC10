function stop = logIter(xhat, ov, state, C)
% LOGITER  fmincon OutputFcn: logs f, g, x, first-order optimality, constraint violation
% and function count per ITERATION (not per evaluation) and saves results/history.mat
% every iteration (guide Step 12).
global HIST
stop = false;
if strcmp(state, 'iter')
    % TODO
end
end
