%% Chapter 1 - Coordinate System Demo
close all; clear; clc

%% -------------------- Settings --------------------
calFile   = 'Data/CalibrationGood.csv';
squatFile = 'Squat.csv';
hdrRows   = 5;
fs = 120;                               % Hz
framesToCheck = [1 105 170];

% Visual3D knee angles in Squat.csv (per the Chapter 1 reference script)
% Knee angles are stored in columns 14:16 in this export.
v3dKneeCols = 14:16;                    % <-- change if your export differs

%% ============================================================
%% Part A - Calibration (Robertson): TM->TA mapping + standing bias
%% ============================================================
% NOTE: This function currently hard-reads CalibrationGood.csv inside.
% So calFile is not passed unless you modify the function to accept it.
% But for now, keep consistent filenames.

[TMTAthigh, TMTAshank, alphabias, betabias, gammabias] = CoordSystemsRobertsonGood;

%% ============================================================
%% Part B - Squat: compute angles at selected frames
%% ============================================================
data = readmatrix(squatFile, "NumHeaderLines", hdrRows);

% Time vector (matches your earlier demos)
t = data(:,1) / fs;

angles_raw_rad  = nan(numel(framesToCheck), 3);
angles_corr_deg = nan(numel(framesToCheck), 3);
angles_v3d_deg  = nan(numel(framesToCheck), 3);

for k = 1:numel(framesToCheck)
    f = framesToCheck(k);

    % FindInstantDataRobertson expects the FULL row (like your original script),
    % and your class code multiplied the entire row by 1000.
    row = data(f,:) * 1000;

    [a,b,g] = FindInstantDataRobertson(row, TMTAthigh, TMTAshank);

    angles_raw_rad(k,:) = [a b g];

    % Bias removed (standing calibration offset), then convert to degrees
    angles_corr_deg(k,:) = rad2deg([a-alphabias, b-betabias, g-gammabias]);

    % Visual3D reference angles
    angles_v3d_deg(k,:) = data(f, v3dKneeCols);
end

%% Results table
T = table(framesToCheck(:), t(framesToCheck(:)), ...
          angles_v3d_deg(:,1), angles_v3d_deg(:,2), angles_v3d_deg(:,3), ...
          angles_corr_deg(:,1), angles_corr_deg(:,2), angles_corr_deg(:,3), ...
          'VariableNames', {'Frame','Time_s', ...
                            'V3D_1','V3D_2','V3D_3', ...
                            'Calc_FE_deg','Calc_AbAd_deg','Calc_Rot_deg'});

disp(T)

%% Optional: quick sanity plot (selected frames only)
figure('Name','Selected Frames: V3D vs Calculated (Bias Removed)'); hold on; grid on
plot(framesToCheck, angles_corr_deg(:,1), 'bo-');
plot(framesToCheck, angles_corr_deg(:,2), 'ro-');
plot(framesToCheck, angles_corr_deg(:,3), 'go-');

plot(framesToCheck, angles_v3d_deg(:,1), 'b--');
plot(framesToCheck, angles_v3d_deg(:,2), 'r--');
plot(framesToCheck, angles_v3d_deg(:,3), 'g--');

xlabel('Frame');
ylabel('Degrees');
legend({'Calc FE','Calc Ab/Ad','Calc Rot','V3D 1','V3D 2','V3D 3'}, 'Location','best');
title('Knee Angles: Calculated (bias removed) vs Visual3D');