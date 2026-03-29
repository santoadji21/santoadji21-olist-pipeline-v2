# Olist Data Engineering Pipeline v2
# https://github.com/santoadji21/santoadji21-olist-pipeline-v2

An end-to-end data engineering project built on the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). The stack combines batch processing, Kafka-based streaming, a PostgreSQL warehouse, Airflow orchestration, and Metabase dashboards.

## Overview

This repository contains two orchestration styles:

- `dags/olist_pipeline_v2.py`: notebook-heavy pipeline using Papermill
- `dags/olist_pipeline_v3.py`: refined pipeline that starts with Kaggle download and uses Python jobs for more stages

The current dataset flow downloads the Kaggle ZIP into `data/raw` and extracts the CSV files into that same folder.

## Architecture

`Kaggle -> data/raw -> Kafka -> Spark/PySpark -> PostgreSQL -> Analytics Views -> Metabase`

## Tech Stack

- Apache Airflow
- Apache Kafka and Zookeeper
- PySpark and Papermill
- PostgreSQL
- Metabase
- Docker Compose
- Make

## Data Layout

The project uses `data/` with these main folders:

- `data/raw`: Kaggle ZIP file and extracted source CSV files
- `data/checkpoint`: Spark streaming checkpoints
- `data/sample`: optional local sample files

Important note:

- We do not use a separate `data/csv` folder in the current setup.
- The Kaggle notebook and downloader now both read and write from `data/raw`.

## Run the Project

### 1. Prepare Kaggle credentials

Create this file in the project root:

```text
.kaggle/kaggle.json
```

Docker mounts that file into the notebook and Airflow containers. The notebook service also sets `KAGGLE_CONFIG_DIR` so the Kaggle CLI can find the credential reliably.

### 2. Initialize Airflow

```bash
make init-airflow
```

### 3. Start all services

```bash
make up
```

Available local services:

- Airflow UI: [http://localhost:8080](http://localhost:8080)
- Kafka UI: [http://localhost:8081](http://localhost:8081)
- Jupyter Lab: [http://localhost:8888](http://localhost:8888)
- Metabase: [http://localhost:3000](http://localhost:3000)
- PostgreSQL: `localhost:5432`

Default Airflow login:

- username: `admin`
- password: `admin`

### 4. Download the dataset

Choose one of these paths:

- Run [notebooks/00_olist_kaggle.ipynb](notebooks/00_olist_kaggle.ipynb) in Jupyter Lab
- Trigger `olist_pipeline_v3` in Airflow so the `download_kaggle` task handles it

Expected result:

- `data/raw/brazilian-ecommerce.zip`
- extracted `*.csv` files in `data/raw/`

### 5. Run the pipeline

Recommended:

- trigger `olist_pipeline_v3` in Airflow for the refined end-to-end flow

Alternative:

- trigger `olist_pipeline_v2` if you want the notebook-driven version

### 6. Build optional SQL assets

```bash
make view
make run-view
make dml
make run-dml
make init-metabase
```

## Make Commands

```bash
make help
make up
make down
make restart
make build
make logs
make ps
make init-airflow
make init-topics
make dml
make run-dml
make view
make run-view
make init-metabase
make init-python-jobs
make benchmark
```

## Benchmark the Success Metric

You can benchmark the pipeline against this target:

- process at least `100000` rows
- finish in under `10` minutes

Run:

```bash
make benchmark
```

Default benchmark settings:

- DAG: `olist_pipeline_v3`
- final table: `warehouse.fact_sales_enriched`
- minimum rows: `100000`
- maximum runtime: `600` seconds

Latest recorded benchmark:

```text
Benchmark Summary
-----------------
DAG ID          : olist_pipeline_v3
Run ID          : benchmark_20260320T074943
Final table     : warehouse.fact_sales_enriched
DAG state       : success
Elapsed time    : 03m 05s (185s)
Final row count : 112650
Row target      : 100000 -> PASS
Time target     : 600s -> PASS
Overall result  : PASS
```

Benchmark screenshot:

![Benchmark result](docs/benchmark.png)

You can override them when needed:

```bash
DAG_ID=olist_pipeline_v2 FINAL_TABLE=warehouse.fact_sales MAX_SECONDS=900 make benchmark
```

## Project Structure

```text
.
├── dags/                  # Airflow DAGs
├── data/                  # Raw data, checkpoints, and samples
├── docker/                # Docker build context
├── docs/                  # Project documentation and images
├── notebooks/             # Notebook-based jobs and exploration
├── scripts/
│   ├── batch/             # Batch warehouse jobs
│   ├── common/            # Shared Python helpers
│   ├── consumer/          # Kafka consumers
│   ├── ingest/            # Dataset ingestion jobs
│   ├── producer/          # Kafka producers
│   ├── quality/           # Data quality checks
│   ├── shell/             # Shell helper scripts used by Make
│   ├── sql/               # SQL execution helpers
│   └── warehouse/         # Fact-building jobs
├── sql/                   # DDL, views, DML, and Metabase SQL
├── docker-compose.yml     # Local infrastructure
├── Makefile               # Common commands
└── README.md              # Project overview
```

## Documentation

- [docs/setup-guide.md](docs/setup-guide.md): setup notes, data paths, and script layout
- `docs/airflow-dags.png`: Airflow DAG screenshot
- `docs/matabase-analytics.png`: Metabase dashboard screenshot
- `docs/olist_warehouse_schema.dbml`: DBML source
- `docs/olist_warehouse_schema.png`: warehouse schema image

## Visual References

### Warehouse schema

![Warehouse schema](docs/olist_warehouse_schema.png)

### Airflow DAG

![Airflow DAG](docs/airflow-dags.png)

### Metabase dashboard

![Metabase dashboard](docs/matabase-analytics.png)
