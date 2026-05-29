# MATLAB Code Organization (Initial Cleanup)

This folder keeps the original chapter scripts intact and adds a few non-breaking cleanup utilities.

## What was added

- `startup_bigbear.m`
  - Adds all chapter folders to MATLAB path from this directory.
  - Warns about duplicate helper names (for example `normalize.m`).

- `prepare_sample_data.m`
  - Creates `Matlab_Code/Sample_Data`.
  - Copies key chapter demo data into a unified folder with standardized names.
  - Does not modify original files.

- Wrapper entry points (for clearer naming):
  - `Chapter_2/inverse_dynamics.m` -> calls legacy `inversedynamic.m`
  - `Chapter_3/time_domain/process_emg.m` -> calls legacy `processemg.m`
  - `Chapter_3/freq_domain/EMG_freq_domain_analysis.m` -> runs legacy `EMG_freq_domian_analysis.m`

## Suggested usage

1. In MATLAB, `cd` into `Matlab_Code`.
2. Run `startup_bigbear` once per session.
3. Run `prepare_sample_data` once to stage clean demo files.

## Why wrappers instead of hard renaming now

Some chapter scripts may call legacy names directly. Wrappers give cleaner names now while preserving compatibility.
