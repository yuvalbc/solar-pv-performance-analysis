# Solar PV Performance Analysis: 60 Rooftop Stations on One Campus

A Data Analyst project on real data from 60 rooftop PV systems on a university campus in Hong Kong, 2021-2023.
The main question: **which stations work well, which don't, and how much energy is being lost?**

**User:** the operations manager of the campus PV fleet.
**Tools:** Python (pandas) for data quality and cleaning → SQL (DuckDB) for KPIs → Power BI for the dashboard.

![Overview](images/dashboard_overview.png)

## Answers at a glance

| Business question | KPI | Answer |
|---|---|---|
| How much did we produce, by month and season? | Total energy, specific yield | 4,659 MWh on measured days. Summer 3.6 kWh per kW per day, winter 2.4. July is 1.8× January |
| Which stations are the most efficient? | Specific yield (kWh ÷ kW) | Zone A6, SQ Apartment1-36, LSK North: about 3.8 to 4 kWh per kW per day |
| Which stations produce less than they should? | Relative Performance Index (RPI) | 16 stations below 0.85. Their gap to a typical station: about 200 MWh |
| How long were stations not working or not reporting? | Availability | 90.2% on average. UG Hall4 Flexible PV was down for most of the period |
| Is a panel-level optimizer worth it? | RPI by group | RPI of 1.07 vs 0.89, and availability of 95% vs 86% (not causal proof) |
| How does the weather affect production? | Yield by rain and temperature | A day with heavy rain produces 48% of a dry day. Heat doesn't hurt production |

## Top 5 insights

1. **The big money is in weak stations, not in outages.** About 35 MWh were lost in outages, but the gap between the 16 weak stations and a typical station is about 200 MWh.
2. **SQ Apartment37-48 produces about a third less than three identical sibling stations**, over the whole period, and it is getting worse since 9/2023. It needs an on-site inspection.
3. **SQ567 Flexible PV almost stopped working:** its RPI dropped from 0.76 to 0.21 in the last quarter.
4. **Stations with an optimizer produce about 20% more per kW**, and the gap holds in a fairer comparison between similar staff-quarters stations too (1.09 vs 0.83).
5. **The campus irradiance sensor drifts:** according to it, irradiance almost doubled in two years while the panels stayed stable. That's why this project doesn't use the Performance Ratio.

![Sibling stations](images/eda_sibling_stations.png)

## Why RPI and not the Performance Ratio

The original plan was the Performance Ratio (yield ÷ irradiation). The quality check showed that the irradiance sensor is not reliable:
- At night it reads 3 W/m² in 2021, 11 in 2022 and 17 in 2023 (it should be 0).
- In 2023 there are more than 3,000 minutes above the solar constant (1361 W/m²), which is impossible.
- The "PR" comes out as 1.22, 0.93 and then 0.58, while the panels' output barely changes.

![Irradiance sensor](images/eda_irradiance_sensor.png)

So I built a **Relative Performance Index (RPI)**: all stations are on the same campus and get the same sun, so each station is compared with the typical station on the same day.

- Daily specific yield = kWh ÷ installed kW
- RPI = station's total energy ÷ total expected energy (fleet median specific yield on that day × station capacity)
- 1.0 = same as the typical station. 0.85 = 15% less.

All KPIs are calculated as a ratio of sums, on valid days only.

## Data problems and decisions

| Problem | Scope | Decision |
|---|---|---|
| Fake zero days: daytime hours missing, night is 0, so the daily sum comes out as 0 | all 60 stations | a day is valid only if every interval has a value (96 or 24) |
| Duplicate rows with conflicting values | 4 hourly files, 8,300 timestamps | no way to know which is right, so the whole day is invalid |
| Negative values and spikes (up to 31,755 kWh in one hour in a 40 kW station) | 10 hourly files | negative or above 1.2 × capacity = invalid |
| Zone A2 produces a third of the expected until 4/2023, then like everyone else | one station | expanded ~3× in 5/2023. RPI only from 1.6.2023 |
| Drifting irradiance sensor | weather | no PR |
| Missing weather rows (up to 4 days in a row) | 2022-2023 | a weather day is valid only with 90% of its minutes |
| Suspicious humidity, wind and visibility | weather | only temperature and rainfall are used |

After cleaning: 49,094 station-days, 91.6% of them valid.

## Dashboard (Power BI)

5 pages, filterable by year and station group:

| Page | What you see |
|---|---|
| Overview | energy, stations, capacity, specific yield, availability, lost energy. Energy by month and seasonality |
| Station comparison | RPI for every station and a full KPI table |
| Weather | yield by rainfall and temperature, and monthly rain vs yield |
| Availability & losses | down days and no-data days, availability over time, and where energy is lost |
| Optimizer | comparison between the groups, including a fairer comparison between similar stations |

![Station comparison](images/dashboard_stations.png)
![Availability and losses](images/dashboard_availability.png)

## Project structure

```
solar-pv-performance-analysis/
├── data/
│   ├── raw/                     # original dataset (not in git)
│   └── processed/               # clean tables: dim_station, dim_date, fact_daily, weather_daily ...
├── notebooks/
│   ├── 01_inventory.ipynb       # business questions, file inventory, station table from the metadata
│   ├── 02_quality.ipynb         # quality check of all 60 stations and the weather data
│   ├── 03_cleaning_merge.ipynb  # cleaning, daily tables, RPI, saving to CSV and DuckDB
│   ├── 04_eda.ipynb             # exploratory analysis and findings log
│   └── 05_kpis_insights.ipynb   # KPIs in SQL and an insights table
├── sql/                         # all KPI queries as files
├── powerbi/SolarPV.pbip         # the dashboard
├── src/helpers.py               # paths and file loading
├── images/                      # charts and screenshots
└── requirements.txt
```

## How to run

1. Download the dataset from Dryad (link below) and extract it into `data/raw`, so you have `data/raw/Dataset/...`.
2. Create an environment and install the packages:

```
python -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt
```

3. Run the notebooks in order, 01 to 05 (from the `notebooks` folder).
4. Open `powerbi/SolarPV.pbip` in Power BI Desktop. If the project is in a different folder: Transform data → Edit parameters → set `DataFolder` to the path of `data/processed`, then Refresh.

## Limitations

- **No causal proof about the optimizer.** The stations also differ in building, roof orientation and age.
- RPI is relative to the fleet. When new, strong stations join, the median goes up and everyone's RPI drops a little.
- Total energy is counted on valid days only, so it is slightly lower than the real production.
- On no-data days we don't know whether the station produced, so they are not counted as lost energy.
- The installed capacity in the metadata is not always right (Zone A2, and probably SQ Apartment37-48 Flexible PV).
- 3 years are not enough to measure panel degradation.

## Data source

Z. Lin, Q. Zhou, Z. Wang, C. Wang, D. Bookhart, M. Leung-Shea. "A high-resolution three-year dataset supporting rooftop photovoltaics (PV) generation analytics". *Scientific Data*, 2025.
Dataset: [https://doi.org/10.5061/dryad.m37pvmd99](https://doi.org/10.5061/dryad.m37pvmd99)
