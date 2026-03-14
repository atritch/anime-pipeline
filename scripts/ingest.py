"""
Fetch the anime dataset from Kaggle and load it into Postgres.

Usage:
    pip install kaggle psycopg2-binary pandas sqlalchemy
    python scripts/ingest.py

Requires ~/.kaggle/kaggle.json for API auth.
Set DATABASE_URL env var or uses default local Postgres.
"""

import os
import zipfile
import tempfile

import pandas as pd
from kaggle.api.kaggle_api_extended import KaggleApi
from sqlalchemy import create_engine


DATASET = "unibahmad/anime-dataset"
TABLE_NAME = "raw_anime"
SCHEMA = "raw"

DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql://localhost:5432/anime_analytics"
)


def download_dataset(dest_dir: str) -> str:
    """Download and extract the dataset from Kaggle."""
    api = KaggleApi()
    api.authenticate()
    api.dataset_download_files(DATASET, path=dest_dir, unzip=True)

    csv_files = [f for f in os.listdir(dest_dir) if f.endswith(".csv")]
    if not csv_files:
        raise FileNotFoundError("No CSV files found in downloaded dataset")

    return os.path.join(dest_dir, csv_files[0])


def load_to_postgres(csv_path: str) -> int:
    """Read CSV and load into Postgres."""
    df = pd.read_csv(csv_path, low_memory=False)

    print(f"Loaded {len(df):,} rows, {len(df.columns)} columns from CSV")

    engine = create_engine(DATABASE_URL)

    with engine.connect() as conn:
        conn.execute(f"CREATE SCHEMA IF NOT EXISTS {SCHEMA}")
        conn.commit()

    df.to_sql(
        TABLE_NAME,
        engine,
        schema=SCHEMA,
        if_exists="replace",
        index=False,
    )

    print(f"Loaded {len(df):,} rows into {SCHEMA}.{TABLE_NAME}")
    return len(df)


def main():
    with tempfile.TemporaryDirectory() as tmp:
        print(f"Downloading {DATASET}...")
        csv_path = download_dataset(tmp)
        print(f"Downloaded to {csv_path}")

        row_count = load_to_postgres(csv_path)
        print(f"Done. {row_count:,} rows ready for dbt.")


if __name__ == "__main__":
    main()
