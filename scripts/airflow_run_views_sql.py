#!/usr/bin/env python3
"""
airflow_run_views_sql.py
Runs analytics view SQL files from inside the Airflow container.
Uses psycopg2 directly — no psql CLI or docker exec needed.
"""

import os
import glob
import psycopg2

DB_HOST     = os.getenv("DB_HOST", "postgres")
DB_PORT     = int(os.getenv("DB_PORT", "5432"))
DB_USER     = os.getenv("DB_USER", "postgres")
DB_PASSWORD = os.getenv("DB_PASSWORD", "postgres")
DB_NAME     = os.getenv("DB_NAME", "olist_dw")

# sql/views is mounted at /opt/airflow/sql in the Airflow container
VIEWS_DIR = os.getenv("VIEWS_DIR", "/opt/airflow/sql/views")

def run():
    print(f"Connecting to PostgreSQL at {DB_HOST}:{DB_PORT}/{DB_NAME} ...")
    conn = psycopg2.connect(
        host=DB_HOST,
        port=DB_PORT,
        user=DB_USER,
        password=DB_PASSWORD,
        dbname=DB_NAME,
    )
    conn.autocommit = True
    cur = conn.cursor()

    # Ensure analytics schema exists
    cur.execute("CREATE SCHEMA IF NOT EXISTS analytics;")
    print("Schema 'analytics' ready.")

    # Run each view SQL file in sorted order
    sql_files = sorted(glob.glob(os.path.join(VIEWS_DIR, "*.sql")))
    if not sql_files:
        raise FileNotFoundError(f"No SQL files found in {VIEWS_DIR}")

    for filepath in sql_files:
        filename = os.path.basename(filepath)
        print(f"Running {filename} ...")
        with open(filepath) as f:
            sql = f.read()
        cur.execute(sql)
        print(f"  -> done.")

    cur.close()
    conn.close()
    print("\nAll analytics views executed successfully.")

if __name__ == "__main__":
    run()
