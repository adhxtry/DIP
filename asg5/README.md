# Digital Image Processing (E9-241) — Assignment 5

## Directory Contents

- `asg5.typ`: Typst source file for the assignment report containing derivations, results, and analysis.
- `asg5.pdf`: Compiled assignment report.
- `problem[1,2].ipynb`: Problem 1 and 2 solutions.
- `setup.py`: Provided experiment setup (dataset loader, seeding, evaluation utilities).
- `models.py`: Shared MLP/CNN model definitions and training loop, used by both notebooks.
- `imbalance_config.json`: Provided class-imbalance configuration for Problem 2.
- `fashion_mnist_assignment_2026/`: Provided Fashion-MNIST subset (train/val/test images and CSV labels). Not tracked in git; see below to obtain it.
- `figs/`: Generated output plots and summary tables.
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

This will automatically create a virtual environment (`.venv`) with Python 3.13 and install all dependencies (`numpy`, `pandas`, `matplotlib`, `pillow`, `scikit-learn`, `torch`, `ipykernel`).

#### Using `pip`

If you prefer to use `pip`, please ensure you have Python 3.13 installed.

Then create the environment and install dependencies:

```bash
python -m venv .venv
source .venv/bin/activate  # On Windows use `.venv\Scripts\activate.ps1`
pip install -r requirements.txt
```

### 2. Dataset

Extract `fashion_mnist_assignment_2026.zip` (provided with the assignment) into this directory so that `fashion_mnist_assignment_2026/{train,val,test}` and the corresponding CSV files are present alongside `setup.py`.

### 3. Run Notebooks

To run the notebooks, ensure you are in the virtual environment that has the required dependencies installed.
