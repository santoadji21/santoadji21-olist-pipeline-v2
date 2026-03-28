FROM apache/airflow:2.8.1

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
    openjdk-17-jre-headless \
    procps \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

USER airflow

RUN pip install --no-cache-dir \
    kafka-python==2.0.2 \
    papermill==2.6.0 \
    jupyter \
    pyspark==3.5.1 \
    psycopg2-binary \
    sqlalchemy \
    kaggle==1.5.6