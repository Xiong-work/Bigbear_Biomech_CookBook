%% Demo: Inverse Dynamics (planar) using inversedynamic.m
close all; clear; clc

% ---- Example snapshot values (replace with your frame data) ----
GRF_h = -110;        % N
GRF_v = 720;         % N
COP   = [0.694,0.0]; % m

% Foot segment (col 1)
foot.m     = 1.2;
foot.Izz   = 0.011;
foot.ax    = -5.33;
foot.ay    = -1.71;
foot.alpha = -20.2;
foot.com   = [0.734,0.089];
foot.prox  = [0.637,0.063];  % ankle joint position

% Shank segment (col 2)  (your old code called this knee/leg)
shank.m     = 2.4;
shank.Izz   = 0.064;
shank.ax    = -1.82;
shank.ay    = -0.56;
shank.alpha = -22.4;
shank.com   = [0.583,0.242];
shank.prox  = [0.541,0.379]; % knee joint position

% Thigh segment (col 3) (your old code called this hip)
thigh.m     = 6.0;
thigh.Izz   = 0.130;
thigh.ax    = 1.01;
thigh.ay    = 0.37;
thigh.alpha = 8.6;
thigh.com   = [0.473,0.566];
thigh.prox  = [0.421,0.708]; % hip joint position

% ---- Build the 13x3 input matrix exactly as inversedynamic.m expects ----
in = packIDInput(foot, shank, thigh, GRF_h, GRF_v, COP);

% ---- Call your function ----
out = inversedynamic(in);

% ---- Pretty output ----
Fx_ankle = out(1); Fy_ankle = out(2); M_ankle = out(3);
Fx_knee  = out(4); Fy_knee  = out(5); M_knee  = out(6);
Fx_hip   = out(7); Fy_hip   = out(8); M_hip   = out(9);

fprintf('ANKLE: Fx=%.3f N, Fy=%.3f N, M=%.3f Nm\n', Fx_ankle, Fy_ankle, M_ankle);
fprintf('KNEE : Fx=%.3f N, Fy=%.3f N, M=%.3f Nm\n', Fx_knee,  Fy_knee,  M_knee);
fprintf('HIP  : Fx=%.3f N, Fy=%.3f N, M=%.3f Nm\n', Fx_hip,   Fy_hip,   M_hip);

%% ---------- helper ----------
function in = packIDInput(foot, shank, thigh, GRF_h, GRF_v, COP)
% Packs the 13x3 input matrix required by inversedynamic.m
% Rows:
% 1 m, 2 Izz, 3 ax, 4 ay, 5 alpha, 6 com_x, 7 com_y, 8 prox_x, 9 prox_y,
% 10 GRF_h, 11 GRF_v, 12 COP_x, 13 COP_y

    in = zeros(13,3);

    % Foot column (1)
    in(:,1) = [foot.m; foot.Izz; foot.ax; foot.ay; foot.alpha; ...
               foot.com(1); foot.com(2); foot.prox(1); foot.prox(2); ...
               GRF_h; GRF_v; COP(1); COP(2)];

    % Shank column (2)
    in(1:9,2) = [shank.m; shank.Izz; shank.ax; shank.ay; shank.alpha; ...
                 shank.com(1); shank.com(2); shank.prox(1); shank.prox(2)];

    % Thigh column (3)
    in(1:9,3) = [thigh.m; thigh.Izz; thigh.ax; thigh.ay; thigh.alpha; ...
                 thigh.com(1); thigh.com(2); thigh.prox(1); thigh.prox(2)];
end