# Digital Image Processing (E9-241) — Assignment 2

## Directory Contents

- `asg2.typ`: Typst source file for the assignment report containing derivations, results, and analysis.
- `asg2.pdf`: Compiled assignment report.
- `problem1.ipynb`: Problem 1 (Histogram equalization on 8-bit and 4-bit images, histogram specification/matching between image pairs, and color image equalization in HSV color space).
- `problem2.ipynb`: Problem 2 (Convolution and filter separability: 2D Gaussian kernel construction, rank-1 separability proof, separable convolution runtime comparison, and unsharp masking).
- `images/`: Input images (`low_contrast.bmp`, `image1.bmp`, `image2.bmp`, `peppers.png`, `peppers_color.png`).
- `figs/`: Generated output plots.
- `pyproject.toml`, `uv.lock`, `.python-version`: `uv` environment configuration files.
- `requirements.txt`: Python package requirements for pip installations.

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
