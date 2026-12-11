function v = unscale(xhat, C)
% UNSCALE  UNNormalised design vector to MDA
%   x_i = lb_i + xhat_i (ub_i - lb_i)  from rep
% Output: v.Au, v.Al, v.b, v.c_kink, v.c_tip, v.H, v.M, v.s_a, v.s_f, v.LE
% fmincon only ever sees and changes x̂. Q3D and EMWET need real values
x = C.lb + xhat(:)'.*(C.ub - C.lb);   % physical design vector (row)

v.x      = x; % full vector
v.Au     = x(C.idx.Au);          
v.Al     = x(C.idx.Al);          
v.b      = x(C.idx.b);         
v.c_kink = x(C.idx.c_kink);      
v.c_tip  = x(C.idx.c_tip);       
v.H      = x(C.idx.H);           
v.M      = x(C.idx.M);           
v.s_a    = x(C.idx.s_a);         
v.s_f    = x(C.idx.s_f);         
v.LE     = x(C.idx.LE);          
end
