# Setup Guide

This document summarizes the current local setup for the Olist pipeline project.

## Data Paths

The active data convention is:

- `data/raw`: Kaggle ZIP file and extracted CSV files
- `data/checkpoint`: Spark Structured Streaming checkpoints
- `data/sample`: optional test or demo data

The project no longer relies on a dedicated `data/csv` folder.

## Kaggle Credentials

Place your Kaggle API key here:

```text
.kaggle/kaggle.json
```

Container behavior:

- Airflow uses `KAGGLE_CONFIG_DIR=/home/airflow/.kaggle`
- Jupyter notebook uses `KAGGLE_CONFIG_DIR=/home/jovyan/work/.kaggle`
- The Kaggle notebook also sets `KAGGLE_CONFIG_DIR` dynamically after it detects `kaggle.json`

## Notebook Download Flow

The Kaggle notebook now does the following:

1. Detects `kaggle.json`
2. Sets `KAGGLE_CONFIG_DIR`
3. Downloads the dataset ZIP into `data/raw`
4. Extracts all CSV files into `data/raw`
5. Reads preview tables from `data/raw`

## Script Layout

The `scripts/` folder is split by responsibility:

- `scripts/ingest`: source download jobs
- `scripts/producer`: Kafka producer jobs
- `scripts/consumer`: Kafka consumer jobs
- `scripts/batch`: batch transformation jobs
- `scripts/warehouse`: fact-building jobs
- `scripts/quality`: data quality checks
- `scripts/sql`: Python helpers for SQL execution
- `scripts/common`: shared helpers
- `scripts/shell`: shell scripts used by `Makefile`

Shell scripts moved under `scripts/shell` to keep the top-level `scripts/` folder focused on Python modules.

## Useful Commands

```bash
make init-airflow
make up
make logs
make init-topics
make view
make run-view
make dml
make run-dml
make init-metabase
make benchmark
```

## Recommended Airflow DAG

Use `olist_pipeline_v3` for the more complete flow because it includes dataset download plus Python-based jobs for several stages.

## Benchmarking

Use the built-in benchmark command to validate the success metric:

```bash
make benchmark
```

The benchmark script will:

1. trigger the DAG
2. poll until the DAG finishes
3. query the final PostgreSQL table row count
4. print PASS or FAIL for runtime and volume

Defaults:

- `DAG_ID=olist_pipeline_v3`
- `FINAL_TABLE=warehouse.fact_sales_enriched`
- `MIN_ROWS=100000`
- `MAX_SECONDS=600`

Latest recorded result:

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

Benchmark image:

![Benchmark result](benchmark.png)
