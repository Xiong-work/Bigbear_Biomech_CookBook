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

## Chapter Map (Current Code Coverage)

- Chapter 1: Kinematics (MoCap)
	- Marker trajectories, coordinate systems, linear kinematics
	- Folder: [Matlab_Code/Chapter_1](Matlab_Code/Chapter_1)
- Chapter 2: Kinetics (Force Plate + Inverse Dynamics)
	- GRF/COP processing, planar inverse dynamics demo
	- Folder: [Matlab_Code/Chapter_2](Matlab_Code/Chapter_2)
- Chapter 3: Signal Processing (sEMG)
	- Time-domain and frequency-domain EMG examples
	- Folder: [Matlab_Code/Chapter_3](Matlab_Code/Chapter_3)
- Chapter 4: Integrated Case Study
	- Onset detection, stick figure visualization, sway area analysis
	- Folder: [Matlab_Code/Chapter_4](Matlab_Code/Chapter_4)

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

## Repository Structure

```text
Bigbear_Biomech_CookBook/
|-- LICENSE
|-- README.md
|-- The COOKBOOK!.md
`-- Matlab_Code/
		|-- startup_bigbear.m
		|-- prepare_sample_data.m
		|-- README.md
		|-- Chapter_1/
		|-- Chapter_2/
		|-- Chapter_3/
		`-- Chapter_4/
```

## Data and Formats

- Languages: MATLAB (primary), Python (optional in future expansion)
- Data formats used in repo: `.mat`, `.csv`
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