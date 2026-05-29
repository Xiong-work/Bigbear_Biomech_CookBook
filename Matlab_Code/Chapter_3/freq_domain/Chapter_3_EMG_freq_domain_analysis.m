%% EMG Frequency-Domain + Residual Analysis (LES + Lumbar Flex/Ext)
close all; clear; clc

%% ---------------- Load data ----------------
scriptDir = fileparts(mfilename('fullpath'));
load(fullfile(scriptDir, 'TrunkData.mat'));

fs_emg  = EMG_FRAME_RATE{4,1};            % Hz
fs_kine = KINEMATICS_FRAME_RATE{4,1};     % Hz

les = LES_O{4,1}(:);                      % EMG (Lumbar Erector Spinae)
lsp = L_SPINE_A_P{4,1}(:,1);              % Lumbar angle (deg), Flex/Ext

% Remove NaNs if present
les = les(~isnan(les));
lsp = lsp(~isnan(lsp));

t_emg  = (0:numel(les)-1)' / fs_emg;
t_kine = (0:numel(lsp)-1)' / fs_kine;

%% ---------------- Quick time-domain plots ----------------
figure('Name','Raw signals');
tiledlayout(2,1,'Padding','compact','TileSpacing','compact');

nexttile; plot(t_emg, les); grid on
title('LES EMG (raw)'); xlabel('Time (s)'); ylabel('Amplitude');

nexttile; plot(t_kine, lsp); grid on
title('Lumbar Flex/Ext angle'); xlabel('Time (s)'); ylabel('Angle (deg)');

%% =========================================================
%% Part 1 - Frequency-domain analysis
%% =========================================================
% EMG best practice: band-pass (e.g., 20-450 Hz) + optional notch before PSD metrics
bp = [20 450];  % Hz (adjust if needed)
les_bp = bandpass(les, bp, fs_emg);

% PSD via Welch (better than raw FFT for noisy EMG)
[fe, Pe] = pwelch(les_bp, hann(2048), 1024, 4096, fs_emg);  % tweak window if needed

% Mean/median frequency from PSD
mf_emg  = meanfrequency(fe, Pe);
mdf_emg = medianfrequency(fe, Pe);

figure('Name','EMG PSD (Welch)');
plot(fe, Pe); grid on
xlim([0 500]);
title(sprintf('LES EMG PSD (Welch) | MF = %.1f Hz, MDF = %.1f Hz', mf_emg, mdf_emg));
xlabel('Frequency (Hz)'); ylabel('Power');

% Motion PSD (low-frequency content; Welch still fine)
[fk, Pk] = pwelch(lsp, hann(512), 256, 2048, fs_kine);

mf_kine  = meanfrequency(fk, Pk);
mdf_kine = medianfrequency(fk, Pk);

figure('Name','Motion PSD (Welch)');
plot(fk, Pk); grid on
xlim([0 min(20, fs_kine/2)]);
title(sprintf('Lumbar Angle PSD (Welch) | MF = %.2f Hz, MDF = %.2f Hz', mf_kine, mdf_kine));
xlabel('Frequency (Hz)'); ylabel('Power');

%% =========================================================
%% Part 2 - Residual analysis (Winter-style scan of cutoff)
%% =========================================================
fcRange = 1:20;   % Hz cutoff scan

[fc_emg, R_emg]  = residualCurve(les_bp, fs_emg,  fcRange, 4);
[fc_kine, R_kine]= residualCurve(lsp,    fs_kine, fcRange, 4);

figure('Name','Residual analysis');
tiledlayout(1,2,'Padding','compact','TileSpacing','compact');

nexttile; plot(fc_emg, R_emg, '-o'); grid on
title('EMG residual vs cutoff');
xlabel('Cutoff frequency (Hz)'); ylabel('Residual (RMS)');
xlim([fcRange(1) fcRange(end)]);

nexttile; plot(fc_kine, R_kine, '-o'); grid on
title('Motion residual vs cutoff');
xlabel('Cutoff frequency (Hz)'); ylabel('Residual (RMS)');
xlim([fcRange(1) fcRange(end)]);

%% ---------------- Print summary ----------------
fprintf('\n=== Frequency-domain metrics (Welch PSD) ===\n');
fprintf('EMG (LES, bandpass %d-%d Hz): MF = %.2f Hz, MDF = %.2f Hz\n', bp(1), bp(2), mf_emg, mdf_emg);
fprintf('Motion (Lumbar angle):        MF = %.3f Hz, MDF = %.3f Hz\n', mf_kine, mdf_kine);

%% ===================== Helper functions =====================

function [fcRange, R] = residualCurve(x, fs, fcRange, order)
    x = x(:);
    R = zeros(numel(fcRange),1);

    for i = 1:numel(fcRange)
        fc = fcRange(i);
        [b,a] = butter(order, fc/(fs/2), 'low');
        x_f = filtfilt(b,a,x);
        resid = x - x_f;
        R(i) = rms(resid);
    end
end

function mf = meanfrequency(f, p)
    mf = sum(f(:).*p(:)) / sum(p(:));
end

function mdf = medianfrequency(f, p)
    f = f(:); p = p(:);

    good = isfinite(f) & isfinite(p) & (p >= 0);
    f = f(good); p = p(good);

    [f, idx] = sort(f);
    p = p(idx);

    c = cumtrapz(f, p);
    total = c(end);

    if total <= 0
        mdf = NaN;
        return
    end

    target = 0.5 * total;
    k = find(c >= target, 1, 'first');

    if isempty(k)
        mdf = f(end);
    elseif k == 1
        mdf = f(1);
    else
        mdf = f(k-1) + (target - c(k-1)) * (f(k) - f(k-1)) / max(c(k) - c(k-1), eps);
    end
end