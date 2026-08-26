# Digital Image Processing (E9-241) — Assignment 1

**Student:** Adheesh Trivedi  
**Report:** `asg1.pdf`

---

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

This project uses `uv` for dependency and Python version management.

### 1. Setup Environment

From this directory, run:

```bash
uv sync
```

This will automatically create a virtual environment (`.venv`) with Python 3.13 and install all dependencies (`numpy`, `matplotlib`, `opencv-python`, `ipykernel`).

### 2. Run Notebooks

- **Jupyter Notebook / Lab:**
  ```bash
  uv run jupyter notebook
  # or
  uv run jupyter lab
  ```
- **VS Code:** Open the folder and select the `.venv (Python 3.13)` interpreter as the notebook kernel.

---

## Packaging for Submission

To create a clean submission archive excluding `.venv`:

- **Using the packaging script:**
  ```bash
  python package.py
  # or
  uv run python package.py
  ```

- **Windows (PowerShell):**
  ```powershell
  Compress-Archive -Path asg1.pdf, problem1.ipynb, problem2-3.ipynb, problem4.ipynb, images, figs, pyproject.toml, uv.lock, .python-version, README.md -DestinationPath asg1_submission.zip -Force
  ```

- **Linux / macOS:**
  ```bash
  zip -r asg1_submission.zip asg1.pdf problem1.ipynb problem2-3.ipynb problem4.ipynb images figs pyproject.toml uv.lock .python-version README.md
  ```
