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

### 1. Setup Environment

#### Using `uv` (Recommended)

Please make sure you have `uv` installed.

From this directory, run:

```bash
uv sync
```

This will automatically create a virtual environment (`.venv`) with Python 3.13 and install all dependencies (`numpy`, `matplotlib`, `opencv-python`, `ipykernel`).

#### Using `pip`

If you prefer to use `pip`, please ensure you have Python 3.13 installed.

Then create the environment and install dependencies:

```bash
python -m venv .venv
source .venv/bin/activate  # On Windows use `.venv\Scripts\activate.ps1`
pip install -r requirements.txt
```

### 2. Run Notebooks

To run the notebooks, ensure you are in the virtual environment that has the required dependencies installed.
