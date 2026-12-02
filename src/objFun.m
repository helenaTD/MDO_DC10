function f = objFun(xhat, C)
% OBJFUN  XDSM step 10, objective for fmincon.
out = evalDesign(xhat, C);
f = out.f;
end
