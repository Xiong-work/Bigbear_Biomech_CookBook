%% Demo: Force Plate GRF + COP (Gait) - clean version
close all; clear; clc

%% -------------------- Settings --------------------
scriptDir = fileparts(mfilename('fullpath'));
dataFile = fullfile(scriptDir, 'Gait_FP_Data.mat');

fs = 2000;          % Hz (force plate)
fc = 60;            % Hz low-pass cutoff
fOrder = 2;
fzThresh = 5;       % N threshold to detect contact (adjust)

% If you want to hardcode stance windows (frames):
useManualWindows = true;
right_on = 3620:4955;
left_on  = 10827:12189;

%% -------------------- Load --------------------
S = load(dataFile);

Fp = S.ForceplateV.Gait.Fp2;   % shorthand
V  = [Fp.Fx, Fp.Fy, Fp.Fz, Fp.Mx, Fp.My, Fp.Mz];   % volt signals (Nx6)

%% -------------------- Volts -> N/Nm conversion --------------------
c = [500; 500; 1000; 300; 200; 150];   % Bertec calibration (your values)
M_v2n = Bertec(c);                      % conversion matrix (must exist)

F = V * M_v2n;                          % Nx6  -> [Fx Fy Fz Mx My Mz] in N/Nm (assumed)

%% -------------------- Filter --------------------
[b,a] = butter(fOrder, fc/(fs/2), 'low');
Ff = filtfilt(b,a, F);

Fx = Ff(:,1); Fy = Ff(:,2); Fz = Ff(:,3);
Mx = Ff(:,4); My = Ff(:,5); Mz = Ff(:,6);

%% -------------------- Contact windows --------------------
if ~useManualWindows
    contact = abs(Fz) > fzThresh;
    d = diff([false; contact; false]);
    starts = find(d== 1);
    ends   = find(d==-1) - 1;

    if numel(starts) < 2
        error('Not enough stance phases detected. Lower fzThresh or check data.');
    end

    right_on = starts(1):ends(1);
    left_on  = starts(2):ends(2);
end

%% -------------------- Time-normalize to 0-100% stance --------------------
nPts = 101;
FxR = timeNormalize(Fx(right_on), nPts);
FyR = timeNormalize(Fy(right_on), nPts);
FzR = timeNormalize(Fz(right_on), nPts);

FxL = timeNormalize(Fx(left_on),  nPts);
FyL = timeNormalize(Fy(left_on),  nPts);
FzL = timeNormalize(Fz(left_on),  nPts);

pct = linspace(0,100,nPts);

%% -------------------- Plot GRFs (force plate on person) --------------------
% If your sign convention is opposite, flip here ONCE.
% Commonly, GRF_on_person = -Force_on_plate (depends on your export).
GRF_FxR =  FxR;         % adjust sign if needed
GRF_FyR =  FyR;
GRF_FzR = -FzR;         % you previously flipped vertical

GRF_FxL = -FxL;         % you previously flipped AP for left
GRF_FyL =  FyL;
GRF_FzL = -FzL;

figure('Name','GRFs (Time-normalized stance)');
tiledlayout(1,2,'Padding','compact','TileSpacing','compact');

nexttile; hold on; grid on
plot(pct, GRF_FxR, 'k',  'LineWidth', 2.5);
plot(pct, GRF_FyR, 'r--','LineWidth', 2.5);
plot(pct, GRF_FzR, 'b',  'LineWidth', 2.5);
title('Right stance GRFs'); xlabel('Stance (%)'); ylabel('Force (N)');
legend('A-P','M-L','Vertical','Location','best'); xlim([0 100]);

nexttile; hold on; grid on
plot(pct, GRF_FxL, 'k',  'LineWidth', 2.5);
plot(pct, GRF_FyL, 'r--','LineWidth', 2.5);
plot(pct, GRF_FzL, 'b',  'LineWidth', 2.5);
title('Left stance GRFs'); xlabel('Stance (%)'); ylabel('Force (N)');
legend('A-P','M-L','Vertical','Location','best'); xlim([0 100]);

%% -------------------- COP (Right stance) --------------------
% Basic COP from moments about plate origin:
% COPx = -My / Fz, COPy =  Mx / Fz  (depends on sign convention!)
% Use a safe Fz to avoid divide-by-near-zero at edges.
FzR_raw = Fz(right_on);
safe = abs(FzR_raw) > fzThresh;

copx = nan(size(FzR_raw));
copy = nan(size(FzR_raw));

copx(safe) = -My(right_on(safe)) ./ FzR_raw(safe);
copy(safe) =  Mx(right_on(safe)) ./ FzR_raw(safe);

figure('Name','COP (Right stance)');
plot(copx, copy, 'k', 'LineWidth', 2);
axis equal; grid on
title('COP path (Right stance)');
xlabel('COP x (m)'); ylabel('COP y (m)');

%% -------------------- Braking vs Propulsion Impulse (A-P) --------------------
% Integrate A-P GRF over time (N*s). Split by sign.
FxR_raw = GRF_FxR;                  % already time-normalized (101 pts)
dt = (numel(right_on)/fs) / (nPts-1);   % approximate dt for normalized curve

brakingImpulse    = trapz(FxR_raw(FxR_raw < 0)) * dt;
propulsionImpulse = trapz(FxR_raw(FxR_raw > 0)) * dt;

fprintf('Right stance A-P impulse (approx): braking = %.3f N*s, propulsion = %.3f N*s\n', ...
    brakingImpulse, propulsionImpulse);

%% ===================== Helper: time normalization =====================
function yN = timeNormalize(y, nPts)
    y = y(:);
    x  = linspace(0,1,numel(y));
    xq = linspace(0,1,nPts);
    yN = interp1(x, y, xq, 'pchip');
end