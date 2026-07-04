# Python

Python/Jupyter companion notebooks for readers without a MATLAB license. MATLAB remains the canonical/reference
implementation for each chapter; these notebooks reproduce the same steps on the same bundled data.

## Available now

- [`Chapter_3_EMG_Processing.ipynb`](Chapter_3_EMG_Processing.ipynb) — port of the Chapter 3 time-domain EMG
  pipeline (`processemg.m` + `Chapter_3_EMG_time_domain.m`): DC removal → band-pass → rectify → linear envelope →
  %MVC normalization → co-contraction index. Includes an "Open in Colab" badge for zero-install use.

## Setup (local)

```bash
pip install -r requirements.txt
jupyter notebook
```

## Still to come

- Python port of the Chapter 3 frequency-domain script (Welch PSD, MNF/MDF, residual analysis)
- Python ports of Chapters 1, 2, and 4, pending validation of this pilot
