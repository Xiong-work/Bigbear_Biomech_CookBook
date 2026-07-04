# Bigbear's Hands-On Cookbook for Biomechanics Analysis

Series 1: Foundations for Movement Analysis

A practical, beginner-friendly, code-first cookbook for biomechanics analysis using real data and MATLAB scripts.

## Author

Xiong Zhao, PhD  
Co-founder of AccMov Health Inc.  
Email: xiong.zhao@accmov.com

## What This Repository Contains

This repository combines:

- Book manuscript content in [Bigbear's Hands-On Cookbook for Biomechanics Analysis - Series 1.md](Bigbear's%20Hands-On%20Cookbook%20for%20Biomechanics%20Analysis%20-%20Series%201.md)
- MATLAB code examples in [Matlab_Code](Matlab_Code)
- Chapter-specific sample datasets (`.csv`, `.mat`) bundled with scripts

The teaching flow is cookbook-style: objectives, ingredients (data), instructions (scripts), and results.

## Code & Data Index

This repo is code-and-data first — the table below is the fastest way to get to a runnable script. The book text explains *why* each script works the way it does; it is not required reading to start running things.

| Section | MATLAB script(s) | Python notebook | Data | Book chapter |
| --- | --- | --- | --- | --- |
| 1.1 Optical MoCap | [`Chapter_1_Coordinate_system.m`](Matlab_Code/Chapter_1/Coordinate_system/Chapter_1_Coordinate_system.m), [`Chapter_1_Linear_Kinematics.m`](Matlab_Code/Chapter_1/Linear_Kinematics/Chapter_1_Linear_Kinematics.m) | — | [`CalibrationGood.csv`](Matlab_Code/Chapter_1/Data/CalibrationGood.csv), [`Squat.csv`](Matlab_Code/Chapter_1/Data/Squat.csv) | [Chapter 1](Bigbear's%20Hands-On%20Cookbook%20for%20Biomechanics%20Analysis%20-%20Series%201.md#chapter-1-kinematics) |
| 1.2 IMU, 1.3 Markerless | none yet | — | none yet | [Chapter 1](Bigbear's%20Hands-On%20Cookbook%20for%20Biomechanics%20Analysis%20-%20Series%201.md#chapter-1-kinematics) (narrative only) |
| 2. Kinetics | [`Chapter_2_GRF_COP.m`](Matlab_Code/Chapter_2/Chapter_2_GRF_COP.m), [`Chapter_2_Sag_Inverse_Dynamics.m`](Matlab_Code/Chapter_2/Chapter_2_Sag_Inverse_Dynamics.m) | — | [`Gait_FP_Data.mat`](Matlab_Code/Chapter_2/Data/Gait_FP_Data.mat) | [Chapter 2](Bigbear's%20Hands-On%20Cookbook%20for%20Biomechanics%20Analysis%20-%20Series%201.md#chapter-2-kinetics) |
| 3. Signal Processing (sEMG) | [`processemg.m`](Matlab_Code/Chapter_3/time_domain/processemg.m), [`Chapter_3_EMG_time_domain.m`](Matlab_Code/Chapter_3/time_domain/Chapter_3_EMG_time_domain.m), [`Chapter_3_EMG_freq_domain_analysis.m`](Matlab_Code/Chapter_3/freq_domain/Chapter_3_EMG_freq_domain_analysis.m) | [`Chapter_3_EMG_Processing.ipynb`](Python/Chapter_3_EMG_Processing.ipynb) ([Open in Colab](https://colab.research.google.com/github/Xiong-work/Bigbear_Biomech_CookBook/blob/main/Python/Chapter_3_EMG_Processing.ipynb)) — time-domain only so far | [`EMGData_SquatTAGM.xlsx`](Matlab_Code/Chapter_3/Data/EMGData_SquatTAGM.xlsx), [`TrunkData.mat`](Matlab_Code/Chapter_3/Data/TrunkData.mat) | [Chapter 3](Bigbear's%20Hands-On%20Cookbook%20for%20Biomechanics%20Analysis%20-%20Series%201.md#chapter-3-signal-processing-semg) |
| 4. Integrated Case Study | [`Chapter_4_muscle_onset_FA.m`](Matlab_Code/Chapter_4/Chapter_4_muscle_onset_FA.m), [`emg_onset_detection.m`](Matlab_Code/Chapter_4/emg_onset_detection.m) | — | none bundled — bring your own multichannel EMG `.mat` | [Chapter 4](Bigbear's%20Hands-On%20Cookbook%20for%20Biomechanics%20Analysis%20-%20Series%201.md#chapter-4-integrated-case-study) |

## Quick Start (MATLAB)

1. Open MATLAB and set the working directory to [Matlab_Code](Matlab_Code).
2. Run:

```matlab
startup_bigbear
```

3. (Optional) Create a clean unified sample-data folder:

```matlab
prepare_sample_data
```

4. Run chapter scripts from their chapter folders. The scripts now resolve bundled data relative to their own folder, so you no longer need to edit hardcoded drive paths.

Notes:

- Chapter entry scripts were renamed to chapter-prefixed filenames for discoverability.
- Most scripts now load their chapter data relative to the script location.
- Chapter 4's EMG batch script prompts for a folder if it cannot find `.mat` files next to the script.

## Quick Start (Python)

Chapter 3 has a Python/Jupyter pilot. Either click the "Open in Colab" badge in the table above for a zero-install
run, or locally:

```bash
cd Python
pip install -r requirements.txt
jupyter notebook Chapter_3_EMG_Processing.ipynb
```

## Repository Structure

```text
Bigbear_Biomech_CookBook/
|-- LICENSE
|-- README.md
|-- Bigbear's Hands-On Cookbook for Biomechanics Analysis - Series 1.md
|-- Matlab_Code/
|       |-- startup_bigbear.m
|       |-- prepare_sample_data.m
|       |-- README.md
|       |-- Chapter_1/
|       |-- Chapter_2/
|       |-- Chapter_3/
|       `-- Chapter_4/
`-- Python/
        |-- README.md
        |-- requirements.txt
        `-- Chapter_3_EMG_Processing.ipynb
```

## Data and Formats

- Languages: MATLAB (primary/canonical), Python (companion notebooks — pilot: Chapter 3)
- Data formats used in repo: `.mat`, `.csv`, `.xlsx`
- Typical biomechanics formats discussed in the book: `.c3d`, `.trc`, `.csv`, `.mat`

## Current Cleanup Status

Initial cleanup has started and includes:

- MATLAB path startup utility
- Sample-data staging utility
- Chapter-prefixed entry scripts
- Relative data loading in chapter demos

Planned next cleanup stages:

- Add chapter-level run instructions and expected outputs
- Expand test/demo validation scripts
- Continue standardizing script/function naming where legacy helpers remain

## Citation and Use

If you use this repository for teaching or research workflows, please cite the project/repository and acknowledge the author.

## License

See [LICENSE](LICENSE).