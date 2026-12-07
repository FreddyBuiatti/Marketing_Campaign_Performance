"""Download the dataset used by this project.

Source: Hugging Face dataset `federicomoreno/marketing-campaign-performance-200k`
File:   data/marketing_campaign_dataset.csv (200,000 rows, 25.7 MB)

Run from the project root:
    python data/download_data.py
"""
import urllib.request
from pathlib import Path

URL = (
    "https://huggingface.co/datasets/federicomoreno/"
    "marketing-campaign-performance-200k/resolve/main/data/marketing_campaign_dataset.csv"
)
DEST = Path(__file__).resolve().parent / "marketing_campaign_dataset.csv"

if __name__ == "__main__":
    print(f"Downloading {URL}")
    urllib.request.urlretrieve(URL, DEST)
    print(f"Saved to {DEST} ({DEST.stat().st_size / 1_000_000:.1f} MB)")
