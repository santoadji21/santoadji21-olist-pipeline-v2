import glob
import os
import psycopg2


def main() -> None:
    conn = psycopg2.connect(
        host=os.getenv("POSTGRES_HOST", "postgres"),
        port=int(os.getenv("POSTGRES_PORT", "5432")),
        dbname=os.getenv("POSTGRES_DB", "olist_dw"),
        user=os.getenv("POSTGRES_USER", "postgres"),
        password=os.getenv("POSTGRES_PASSWORD", "postgres"),
    )
    conn.autocommit = True
    cur = conn.cursor()

    cur.execute("CREATE SCHEMA IF NOT EXISTS analytics;")

    for file_path in sorted(glob.glob("/opt/airflow/sql/views/*.sql")):
        print(f"Running {file_path}")
        with open(file_path, "r", encoding="utf-8") as f:
            cur.execute(f.read())

    cur.close()
    conn.close()
    print("All analytics views created successfully.")


if __name__ == "__main__":
    main()