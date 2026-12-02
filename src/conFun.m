function [c, ceq] = conFun(xhat, C)
% CONFUN  XDSM steps 7-9, inequality constraints for fmincon (no equality constraints).
out = evalDesign(xhat, C);
c = out.g;
ceq = [];
end
