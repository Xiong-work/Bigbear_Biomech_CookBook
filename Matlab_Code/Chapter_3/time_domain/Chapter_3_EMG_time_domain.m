%% EMG Time-Domain Demo (Linear Envelope + %MVC + CCI)
close all; clear; clc

%% ---------------- Settings ----------------
scriptDir = fileparts(mfilename('fullpath'));
file = fullfile(scriptDir, 'EMGData_SquatTAGM.xlsx');

fs = 2040;     % Hz
fcLE = 6;      % Hz low-pass cutoff for linear envelope
ord  = 2;      % Butterworth order

% Excel ranges (matching your original)
rng.MV_TA = "A4:A82827";
rng.MV_GM = "B4:B44985";
rng.SQ_TA = "C4:C13195";
rng.SQ_GM = "D4:D13195";

%% ---------------- Read data ----------------
MV_TA = readmatrix(file, "Range", rng.MV_TA);
MV_GM = readmatrix(file, "Range", rng.MV_GM);
SQ_TA = readmatrix(file, "Range", rng.SQ_TA);
SQ_GM = readmatrix(file, "Range", rng.SQ_GM);

MV_TA = MV_TA(:); MV_TA = MV_TA(~isnan(MV_TA));
MV_GM = MV_GM(:); MV_GM = MV_GM(~isnan(MV_GM));
SQ_TA = SQ_TA(:); SQ_TA = SQ_TA(~isnan(SQ_TA));
SQ_GM = SQ_GM(:); SQ_GM = SQ_GM(~isnan(SQ_GM));

n = min([numel(SQ_TA), numel(SQ_GM)]);
SQ_TA = SQ_TA(1:n);
SQ_GM = SQ_GM(1:n);

t = (0:n-1)'/fs;

%% ---------------- Process EMG (linear envelope) ----------------
le_MV_TA = processemg(MV_TA, fs, fcLE, ord);
le_MV_GM = processemg(MV_GM, fs, fcLE, ord);
le_SQ_TA = processemg(SQ_TA, fs, fcLE, ord);
le_SQ_GM = processemg(SQ_GM, fs, fcLE, ord);

%% ---------------- Normalize to MVC peak (%MVC) ----------------
mvc_TA = max(le_MV_TA);
mvc_GM = max(le_MV_GM);

if mvc_TA <= 0 || mvc_GM <= 0
    error('MVC envelope peak is non-positive. Check MVIC signals / processemg output.');
end

SQ_TA_pct = 100 * (le_SQ_TA / mvc_TA);
SQ_GM_pct = 100 * (le_SQ_GM / mvc_GM);

%% ---------------- Plot ----------------
figure('Name','EMG (%MVC) during Squat'); hold on; grid on
plot(t, SQ_TA_pct, 'LineWidth', 1.5);
plot(t, SQ_GM_pct, 'LineWidth', 1.5);
title('TA & GM during Squat (%MVC)');
xlabel('Time (s)'); ylabel('EMG (%MVC)');
legend({'TA','GM'}, 'Location','best');

%% ---------------- Co-Contraction Index (CCI) ----------------
usePercentMVC = true;

if usePercentMVC
    m1 = SQ_TA_pct;
    m2 = SQ_GM_pct;
else
    m1 = le_SQ_TA;
    m2 = le_SQ_GM;
end

cci = calcCCI_Rudolph(m1, m2, t);

fprintf('CCI (TA vs GM) = %.3f\n', cci);

%% ===================== Helper functions =====================

function cci = calcCCI_Rudolph(m1, m2, t)
    m1 = m1(:); m2 = m2(:); t = t(:);

    if numel(m1) ~= numel(m2) || numel(m1) ~= numel(t)
        error('m1, m2, and t must have the same length.');
    end

    m1 = max(m1, 0);
    m2 = max(m2, 0);

    hi = max(m1, m2);
    lo = min(m1, m2);

    epsDen = 1e-12;
    ratio = lo ./ max(hi, epsDen);

    cci_t = ratio .* (lo + hi);
    cci = trapz(t, cci_t);
end