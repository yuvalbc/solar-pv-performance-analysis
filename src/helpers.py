"""Functions used in several notebooks: paths and file loading."""
from pathlib import Path

import pandas as pd

# paths relative to the notebooks folder (the notebooks are run from there)
RAW = Path("../data/raw")
DATA_DIR = RAW / "Dataset" / "Time series dataset"
PROCESSED = Path("../data/processed")
DB_PATH = Path("../data/solar.duckdb")

PV = DATA_DIR / "PV generation dataset"
SITE_WITH = PV / "PV stations with panel level optimizer" / "Site level dataset"
SITE_WITHOUT = PV / "PV stations without panel level optimizer" / "Site level dataset"
MET = DATA_DIR / "Meteorological dataset"


def load_station(file, has_optimizer):
    """Load the generation file of one station, with short column names."""
    folder = SITE_WITH if has_optimizer else SITE_WITHOUT
    df = pd.read_csv(folder / f"{file}.csv")
    df["Time"] = pd.to_datetime(df["Time"])
    df = df.rename(columns={"Time": "time", "generation(kWh)": "energy_kwh", "power(W)": "power_w"})
    return df


def load_weather(var):
    """Load one weather variable for all 3 years (one file per year) into a single table."""
    parts = []
    for year in [2021, 2022, 2023]:
        path = MET / var / f"{var}_{year}.csv"
        if path.exists():
            df = pd.read_csv(path)
            df["Time"] = pd.to_datetime(df["Time"], format="%Y/%m/%d %H:%M")
        else:
            # Rainfall_2021 is an Excel file, and there Time already comes as a date
            df = pd.read_excel(path.with_suffix(".xlsx"))
        parts.append(df)
    df = pd.concat(parts, ignore_index=True)
    return df.rename(columns={"Time": "time"})
