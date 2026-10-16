from pathlib import Path
import zipfile

OUTPUT_ZIP = Path("../Adheesh-Trivedi-Lab3-DIP.zip")
CURRENT_DIR = Path(__file__).resolve().parent

INCLUDED_ITEMS = [
    "asg3.pdf",
    "requirements.txt",
    "problem1.ipynb",
    "problem2.ipynb",
    "problem3.ipynb",
    "problem4.ipynb",
    "images",
    "figs/4_goldhill_video.mp4",
    "pyproject.toml",
    "uv.lock",
    ".python-version",
    "README.md",
]

def create_zip():
    print(f"Creating {OUTPUT_ZIP.name}...")
    with zipfile.ZipFile(OUTPUT_ZIP, "w", zipfile.ZIP_DEFLATED) as zipf:
        for item_name in INCLUDED_ITEMS:
            item_path = CURRENT_DIR / item_name
            if not item_path.exists():
                print(f"Warning: {item_name} not found, skipping.")
                continue

            if item_path.is_file():
                zipf.write(item_path, arcname=item_name)
                print(f"\tAdded file: {item_name}")
            elif item_path.is_dir():
                for file_path in item_path.rglob("*"):
                    if file_path.is_file() and not file_path.name.startswith("."):
                        arcname = file_path.relative_to(CURRENT_DIR)
                        zipf.write(file_path, arcname=str(arcname))
                        print(f"\tAdded file: {arcname}")

    print(f"\nSuccessfully generated {OUTPUT_ZIP.name} ({OUTPUT_ZIP.stat().st_size / (1024 * 1024):.2f} MB)")

if __name__ == "__main__":
    create_zip()
