# Anime Analytics Pipeline

An end-to-end data pipeline demonstrating **ingestion → warehouse → transformation → visualization** using a 71K-row anime dataset from Kaggle.

I wanted to play with a fun dataset end-to-end — pull it from an API, land it in Postgres, shape it through dbt, and build something you can actually look at in a browser.

## Pipeline

```
  Kaggle API          Postgres             dbt                    Dashboard
┌───────────┐    ┌──────────────┐    ┌──────────────┐    ┌──────────────────┐
│  Extract   │───▶│  Load (raw)  │───▶│  Transform   │───▶│  Visualize       │
│  (Python)  │    │              │    │  stg → int   │    │  (Interactive    │
│            │    │              │    │  int → mart   │    │   HTML/JS)       │
└───────────┘    └──────────────┘    └──────────────┘    └──────────────────┘
```

## Architecture

### Layer Responsibilities

| Layer | Purpose | Naming Convention |
|-------|---------|-------------------|
| **Ingestion** | Fetch from Kaggle API, load into Postgres | `scripts/ingest.py` |
| **Staging** | 1:1 with source. Clean, rename, cast. No joins. | `stg_{source}__{entity}` |
| **Intermediate** | Business logic, joins, aggregations. Not for end users. | `int_{domain}__{concept}` |
| **Marts** | Final consumption layer. One model per business question. | `{domain}__{report}` |
| **Dashboard** | Interactive HTML visualizations of mart outputs | `dashboard/` |

### Data Model

```
raw_anime (seed)
  └─▶ stg_anime__titles          (clean, cast, rename)
       ├─▶ stg_anime__tags       (explode comma-separated tags)
       │
       ├─▶ int_anime__studio_performance   (studio-level aggregates)
       ├─▶ int_anime__genre_trends         (genre x year metrics)
       └─▶ int_anime__seasonal_patterns    (seasonal release analysis)
            │
            ├─▶ studio_rankings     (leaderboard with composite scoring)
            ├─▶ genre_report        (genre health + trend signals)
            └─▶ seasonal_insights   (best release windows)
```

### Design Principles

- **Staging models are dead simple** — rename to snake_case, cast types, nullify empties. Nothing else.
- **Intermediate models own the logic** — joins, window functions, and business rules live here.
- **Mart models are the API** — they answer specific business questions for dashboards and analysts.
- **Every model has tests** — `unique`/`not_null` on keys, composite uniqueness on aggregates, plus custom data quality tests.
- **Macros for reuse** — shared logic like `classify_era()` is extracted into macros.

## Project Structure

```
├── scripts/
│   └── ingest.py                  # Fetch from Kaggle → load into Postgres
├── seeds/
│   └── raw_anime.csv              # Sample data (5K rows for quick runs)
├── models/
│   ├── staging/
│   │   ├── stg_anime__titles.sql
│   │   └── stg_anime__tags.sql
│   ├── intermediate/
│   │   ├── int_anime__studio_performance.sql
│   │   ├── int_anime__genre_trends.sql
│   │   └── int_anime__seasonal_patterns.sql
│   └── marts/
│       ├── studio_rankings.sql
│       ├── genre_report.sql
│       └── seasonal_insights.sql
├── tests/
│   ├── assert_ratings_in_range.sql
│   └── assert_no_future_releases.sql
├── macros/
│   └── classify_era.sql
├── dashboard/
│   └── index.html                 # Interactive visualizations
└── dbt_project.yml
```

## Quick Start

### 1. Ingest
```bash
# Requires: kaggle API credentials (~/.kaggle/kaggle.json)
pip install kaggle psycopg2-binary pandas
python scripts/ingest.py
```

### 2. Transform
```bash
pip install dbt-postgres
dbt deps
dbt seed        # load sample data
dbt run         # build all models
dbt test        # run tests
```

### 3. Visualize
```bash
# Open the dashboard
open dashboard/index.html
```

## Dataset

[Anime Dataset](https://www.kaggle.com/datasets/unibahmad/anime-dataset) — 71K titles with ratings, studios, genres, seasons, and credits. CC0 Public Domain.

## About

Built by [Avery Tritch](https://linkedin.com/in/avery-tritch) — Data Engineer at [Case Status](https://www.casestatus.com).

Always looking for excuses to build stuff with interesting data.
