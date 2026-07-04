%% Chapter 1 - Linear Kinematics Demo
close all; clear; clc

%% ---------- Load data ----------
scriptDir = fileparts(mfilename('fullpath'));
file = fullfile(scriptDir, '..', 'Data', 'Squat.csv');
startRow = 5;           % header rows to skip
fs = 120;               % Hz
fc = 6;                 % Hz (low-pass cutoff)
colTime = 1;
colRTHPA_Z = 100;       % <- confirm this is RTHPA Z in your CSV
colLKnee_FE = 5;        % <- confirm this is LEFT KNEE flex/ext (X axis)

D = readmatrix(file, "NumHeaderLines", startRow);

t = D(:, colTime) / fs;               % seconds (assuming first column is frame index)
rthpa = D(:, colRTHPA_Z);             % displacement (m or mm depending on export)
lknee = D(:, colLKnee_FE);            % degrees

% Butterworth (2nd order) + dual-pass filtering
[b,a] = butter(2, fc/(fs/2), 'low');

%% ============================================================
%% Part 1 - RTHPA displacement, velocity, acceleration (raw vs filtered)
%% ============================================================
rthpa_f = filtfilt(b,a,rthpa);

% Use gradient for central difference (handles edges gracefully)
v_raw = gradient(rthpa, t);
a_raw = gradient(v_raw, t);

v_f = gradient(rthpa_f, t);
a_f = gradient(v_f, t);

% ---- Plot (Raw) ----
figure('Name','RTHPA (Raw)');
tiledlayout(3,1,"Padding","compact","TileSpacing","compact");

nexttile; plot(t, rthpa); grid on
title('RTHPA Z - Displacement (Raw)');
xlabel('Time (s)'); ylabel('Displacement');

nexttile; plot(t, v_raw); grid on
title('RTHPA Z - Velocity (Central Difference)');
xlabel('Time (s)'); ylabel('Velocity (units/s)');

nexttile; plot(t, a_raw); grid on
title('RTHPA Z - Acceleration (Central Difference)');
xlabel('Time (s)'); ylabel('Acceleration (units/s^2)');

% ---- Plot (Filtered) ----
figure('Name','RTHPA (Filtered)');
tiledlayout(3,1,"Padding","compact","TileSpacing","compact");

nexttile; plot(t, rthpa_f); grid on
title(sprintf('RTHPA Z - Displacement (Filtered, Butterworth %dnd, %g Hz)', 2, fc));
xlabel('Time (s)'); ylabel('Displacement');

nexttile; plot(t, v_f); grid on
title('RTHPA Z - Velocity (from Filtered Displacement)');
xlabel('Time (s)'); ylabel('Velocity (units/s)');

nexttile; plot(t, a_f); grid on
title('RTHPA Z - Acceleration (from Filtered Displacement)');
xlabel('Time (s)'); ylabel('Acceleration (units/s^2)');

%% ============================================================
%% Part 2 - LEFT KNEE flex/ext: filter, split cycles, time-normalize, ensemble avg
%% ============================================================
lknee_f = filtfilt(b,a,lknee);

% Pick cycle boundaries (click start/end points; 7 clicks = 3 cycles)
figure('Name','Pick cycle boundaries');
plot(t, lknee_f, 'LineWidth', 1); grid on
title('LEFT KNEE Flex/Ext (Filtered) - Click 7 points: start/end of 3 cycles');
xlabel('Time (s)'); ylabel('Angle (deg)');
[xClick, ~] = ginput(7);
close

idx = round(xClick);                 % convert x (time axis in plot) to index? careful:
% If your x-axis is time, you should convert time->index:
% idx = round(interp1(t, 1:numel(t), xClick, 'nearest', 'extrap'));

% --- safer conversion (recommended) ---
idx = round(interp1(t, 1:numel(t), xClick, 'nearest', 'extrap'));
idx = max(1, min(numel(lknee_f), idx));  % clamp

% Split into 3 cycles using points (1-3, 3-5, 5-7)
cyc1 = lknee_f(idx(1):idx(3));
cyc2 = lknee_f(idx(3):idx(5));
cyc3 = lknee_f(idx(5):idx(7));

% Time-normalize each to 101 points (0-100%)
nPts = 101;
x1 = linspace(0,1,numel(cyc1));  xq = linspace(0,1,nPts);
x2 = linspace(0,1,numel(cyc2));
x3 = linspace(0,1,numel(cyc3));

cyc1n = interp1(x1, cyc1, xq, 'spline');
cyc2n = interp1(x2, cyc2, xq, 'spline');
cyc3n = interp1(x3, cyc3, xq, 'spline');

M = [cyc1n; cyc2n; cyc3n];        % 3 x 101
ens = mean(M, 1);

% Plot cycles + ensemble mean
figure('Name','LEFT KNEE - Time Normalized Cycles');
plot(0:100, M(1,:), 'r'); hold on; grid on
plot(0:100, M(2,:), 'r');
plot(0:100, M(3,:), 'r');
hEns = plot(0:100, ens, 'k', 'LineWidth', 2);
hold off

title('LEFT KNEE Flex/Ext - 3 Cycles (Red) + Ensemble Average (Black)');
xlabel('Squat Cycle (%)');
ylabel('Angle (deg)');
legend({'Cycle 1','Cycle 2','Cycle 3','Ensemble Avg'}, 'Location','best');
xlim([0 100]);