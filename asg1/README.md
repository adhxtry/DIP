# Digital Image Processing (E9-241) — Assignment 1

## Directory Contents

- `asg1.pdf`: Final assignment report containing derivations, results, and analysis.
- `problem1.ipynb`: Problem 1 (RGB to YCbCr conversion, channel variance, 4:2:0 subsampling, and artifact analysis).
- `problem2-3.ipynb`: Problems 2 & 3 (Histogram computation, statistical moments, 6-bit quantization via bin aggregation, Otsu's binarization, inversion proof, and +20 offset clipping analysis).
- `problem4.ipynb`: Problem 4 (Two-pass 8-connected component labeling and largest character highlighting in red over the original image).
- `images/`: Input images (`fabric.png`, `coins.png`, `quote.png`).
- `figs/`: Generated output figures.
- `pyproject.toml`, `uv.lock`, `.python-version`: `uv` environment configuration files.

---

## Environment Setup and Execution

This project uses [`uv`](https://github.com/astral-sh/uv) for dependency and Python version management.

### 1. Setup Environment

Please make sure you have `uv` installed.

From this directory, run:

```bash
uv sync
```

This will automatically create a virtual environment (`.venv`) with Python 3.13 and install all dependencies (`numpy`, `matplotlib`, `opencv-python`, `ipykernel`).

### 2. Run Notebooks

**VS Code:** Open the folder and select the `.venv (Python 3.13)` interpreter as the notebook kernel.
