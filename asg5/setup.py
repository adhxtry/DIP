from __future__ import annotations

import random
from pathlib import Path

import numpy as np
import pandas as pd
import torch
from PIL import Image
from sklearn.metrics import accuracy_score, confusion_matrix, f1_score, recall_score
from torch.utils.data import Dataset, DataLoader

SEED = 42
EPOCHS = 8
BATCH_SIZE = 64
LR = 1e-3
NUM_CLASSES = 10
DATA_ROOT = Path("fashion_mnist_assignment_2026")
DEVICE = torch.device("cuda" if torch.cuda.is_available() else "cpu")
CLASS_NAMES = [
    "T-shirt/top", "Trouser", "Pullover", "Dress", "Coat",
    "Sandal", "Shirt", "Sneaker", "Bag", "Ankle boot",
]


def set_seed(seed: int = SEED) -> None:
    random.seed(seed)
    np.random.seed(seed)
    torch.manual_seed(seed)
    if torch.cuda.is_available():
        torch.cuda.manual_seed_all(seed)
    torch.backends.cudnn.benchmark = False
    torch.backends.cudnn.deterministic = True
    torch.use_deterministic_algorithms(True, warn_only=True)


class FashionSubset(Dataset):
    def __init__(self, split: str, root=DATA_ROOT, selected_files=None):
        if split not in ("train", "val", "test"):
            raise ValueError("split must be train, val, or test")
        self.root = Path(root)
        self.df = pd.read_csv(self.root / f"{split}.csv")
        if not {"image", "label"}.issubset(self.df.columns):
            raise ValueError("CSV requires image and label columns")
        if selected_files is not None:
            selected_files = list(selected_files)
            if len(set(selected_files)) != len(selected_files):
                raise ValueError("Duplicate image identifiers in selection")
            self.df = self.df[self.df["image"].isin(selected_files)].copy()
            if len(self.df) != len(selected_files):
                raise ValueError("Some selected identifiers are absent from the CSV")
        self.df = self.df.reset_index(drop=True)

    def __len__(self):
        return len(self.df)

    def __getitem__(self, idx):
        row = self.df.iloc[idx]
        with Image.open(self.root / str(row["image"])) as image:
            pixels = np.asarray(image.convert("L"), dtype=np.float32).copy()
        if pixels.shape != (28, 28):
            raise ValueError(f"Expected 28x28 image, found {pixels.shape}")
        x = torch.from_numpy(pixels).unsqueeze(0) / 255.0
        return x, int(row["label"])


def make_loader(dataset, shuffle=False, sampler=None, seed=SEED):
    generator = torch.Generator().manual_seed(seed)
    return DataLoader(
        dataset, batch_size=BATCH_SIZE,
        shuffle=shuffle if sampler is None else False,
        sampler=sampler, num_workers=0, generator=generator,
    )


def get_loaders(root=DATA_ROOT):
    train = FashionSubset("train", root)
    val = FashionSubset("val", root)
    test = FashionSubset("test", root)
    return make_loader(train, shuffle=True), make_loader(val), make_loader(test)


def count_parameters(model):
    return sum(parameter.numel() for parameter in model.parameters())


@torch.no_grad()
def evaluate(model, loader):
    model.eval()
    criterion = torch.nn.CrossEntropyLoss(reduction="sum")
    total_loss = 0.0
    labels, predictions = [], []
    model_device = next(model.parameters()).device
    for inputs, targets in loader:
        inputs, targets = inputs.to(model_device), targets.to(model_device)
        logits = model(inputs)
        total_loss += criterion(logits, targets).item()
        labels.extend(targets.cpu().tolist())
        predictions.extend(logits.argmax(1).cpu().tolist())
    n = len(labels)
    if not n:
        raise ValueError("Cannot evaluate an empty dataset")
    return {
        "loss": total_loss / n,
        "accuracy": accuracy_score(labels, predictions),
        "macro_f1": f1_score(labels, predictions, labels=list(range(10)), average="macro", zero_division=0),
        "recall": recall_score(labels, predictions, labels=list(range(10)), average=None, zero_division=0),
        "confusion_matrix": confusion_matrix(labels, predictions, labels=list(range(10))),
    }
