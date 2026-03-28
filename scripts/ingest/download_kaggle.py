"""
Download Olist Brazilian E-Commerce dataset from Kaggle.

This script:
  1. Checks for Kaggle credentials
  2. Downloads the dataset ZIP from Kaggle
  3. Extracts all CSV files to DATA_PATH/raw
  4. Validates that expected files are present

Requires:
  - KAGGLE_CONFIG_DIR or ~/.kaggle/kaggle.json
  - DATA_PATH env var (set by Airflow docker-compose)
"""

import os
import subprocess
import sys
import zipfile
from pathlib import Path


# ── Configuration ──────────────────────────────────────────────────────────
DATASET = "olistbr/brazilian-ecommerce"
ZIP_FILENAME = "brazilian-ecommerce.zip"

EXPECTED_FILES = [
    "olist_customers_dataset.csv",
    "olist_geolocation_dataset.csv",
    "olist_order_items_dataset.csv",
    "olist_order_payments_dataset.csv",
    "olist_order_reviews_dataset.csv",
    "olist_orders_dataset.csv",
    "olist_products_dataset.csv",
    "olist_sellers_dataset.csv",
    "product_category_name_translation.csv",
]


def get_raw_dir() -> Path:
    """Resolve the raw data directory from DATA_PATH env var."""
    data_path = os.getenv("DATA_PATH")
    if not data_path:
        raise EnvironmentError("DATA_PATH environment variable is not set")
    raw_dir = Path(data_path) / "raw"
    raw_dir.mkdir(parents=True, exist_ok=True)
    return raw_dir


def check_kaggle_credentials() -> None:
    """Verify that Kaggle credentials are available."""
    config_dir = os.getenv("KAGGLE_CONFIG_DIR", os.path.expanduser("~/.kaggle"))
    kaggle_json = Path(config_dir) / "kaggle.json"

    if not kaggle_json.exists():
        raise FileNotFoundError(
            f"Kaggle credentials not found at {kaggle_json}. "
            "Mount your .kaggle/kaggle.json into the container."
        )
    print(f"[INFO] Kaggle credentials found: {kaggle_json}")


def download_dataset(raw_dir: Path) -> Path:
    """Download dataset ZIP from Kaggle into raw_dir."""
    zip_path = raw_dir / ZIP_FILENAME

    # Skip download if CSV files already exist
    existing = {p.name for p in raw_dir.glob("*.csv")}
    if existing.issuperset(EXPECTED_FILES):
        print("[INFO] All CSV files already present — skipping download")
        return zip_path

    print(f"[INFO] Downloading '{DATASET}' from Kaggle …")
    cmd = [
        "kaggle", "datasets", "download",
        "-d", DATASET,
        "-p", str(raw_dir),
    ]
    proc = subprocess.run(
        cmd,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
    )
    print(proc.stdout)
    if proc.returncode != 0:
        raise RuntimeError(f"Kaggle download failed (exit {proc.returncode})")

    # Resolve actual zip filename in case Kaggle names it differently
    if not zip_path.exists():
        candidates = sorted(raw_dir.glob("*.zip"))
        if not candidates:
            raise FileNotFoundError(f"No ZIP file found in {raw_dir} after download")
        zip_path = candidates[0]
        print(f"[INFO] Using ZIP: {zip_path.name}")

    print(f"[DONE] Download complete: {zip_path}")
    return zip_path


def extract_zip(zip_path: Path, raw_dir: Path) -> None:
    """Extract CSV files from the downloaded ZIP into raw_dir."""
    if not zip_path.exists():
        print("[INFO] No ZIP to extract — assuming CSVs were already present")
        return

    print(f"[INFO] Extracting {zip_path.name} → {raw_dir}")
    with zipfile.ZipFile(zip_path, "r") as zf:
        zf.extractall(raw_dir)
    print("[DONE] Extraction complete")

    # Clean up the ZIP to save space
    zip_path.unlink()
    print(f"[INFO] Removed {zip_path.name} to save disk space")


def validate_files(raw_dir: Path) -> None:
    """Ensure all expected CSV files are present."""
    existing = {p.name for p in raw_dir.glob("*.csv")}
    missing = [f for f in EXPECTED_FILES if f not in existing]

    print(f"[INFO] Found {len(existing)} CSV file(s) in {raw_dir}")
    for name in sorted(existing):
        print(f"  ✓ {name}")

    if missing:
        print("[ERROR] Missing required files:")
        for m in missing:
            print(f"  ✗ {m}")
        raise RuntimeError(
            f"Validation failed: {len(missing)} file(s) missing — {missing}"
        )

    print(f"[DONE] All {len(EXPECTED_FILES)} required CSV files are present")


def main() -> None:
    print("=" * 60)
    print("  Olist Kaggle Dataset Downloader")
    print("=" * 60)

    check_kaggle_credentials()
    raw_dir = get_raw_dir()

    zip_path = download_dataset(raw_dir)
    extract_zip(zip_path, raw_dir)
    validate_files(raw_dir)

    print("=" * 60)
    print("  Dataset ready!")
    print("=" * 60)


if __name__ == "__main__":
    main()
