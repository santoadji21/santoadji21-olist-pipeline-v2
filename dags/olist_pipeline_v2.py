from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.bash import BashOperator
from airflow.utils.task_group import TaskGroup
from datetime import datetime

from kafka.admin import KafkaAdminClient, NewTopic

# -----------------------
# Kafka topic init
# -----------------------
def create_kafka_topics():
    admin = KafkaAdminClient(
        bootstrap_servers="kafka:9092",
        client_id="airflow-topic-init"
    )

    topics = [
        "olist.orders",
        "olist.order_items",
        "olist.payments",
    ]

    existing = set(admin.list_topics())

    new_topics = [
        NewTopic(name=t, num_partitions=1, replication_factor=1)
        for t in topics if t not in existing
    ]

    if new_topics:
        admin.create_topics(new_topics)
        print("Created topics:", [t.name for t in new_topics])
    else:
        print("Topics already exist")

    admin.close()


# -----------------------
# DAG
# -----------------------
default_args = {
    "owner": "aji",
    "retries": 1,
}

with DAG(
    dag_id="olist_pipeline_v2",
    default_args=default_args,
    start_date=datetime(2026, 3, 19),
    schedule_interval=None,
    catchup=False,
) as dag:

    # -----------------------
    # 1. Init Kafka
    # -----------------------
    init_topics = PythonOperator(
        task_id="init_topics",
        python_callable=create_kafka_topics,
    )

    # -----------------------
    # 2. Producers
    # -----------------------
    with TaskGroup("producers") as producers:

        orders_producer = BashOperator(
            task_id="orders_producer",
            bash_command="""
            mkdir -p /opt/airflow/notebooks/output && \
            papermill \
            /opt/airflow/notebooks/02_orders_kafka_producer_full.ipynb \
            /opt/airflow/notebooks/output/02_orders_out.ipynb
            """
        )

        items_producer = BashOperator(
            task_id="order_items_producer",
            bash_command="""
            mkdir -p /opt/airflow/notebooks/output && \
            papermill \
            /opt/airflow/notebooks/07_order_items_kafka_producer_full.ipynb \
            /opt/airflow/notebooks/output/07_items_out.ipynb
            """
        )

        payments_producer = BashOperator(
            task_id="payments_producer",
            bash_command="""
            mkdir -p /opt/airflow/notebooks/output && \
            papermill \
            /opt/airflow/notebooks/10_payments_kafka_producer_full.ipynb \
            /opt/airflow/notebooks/output/10_payments_out.ipynb
            """
        )

    # -----------------------
    # 3. Dimensions
    # -----------------------
    with TaskGroup("dimensions") as dimensions:

        dim_customer = BashOperator(
            task_id="dim_customer",
            bash_command="""
            mkdir -p /opt/airflow/notebooks/output && \
            papermill \
            /opt/airflow/notebooks/04_customers_batch_dimension.ipynb \
            /opt/airflow/notebooks/output/04_customers_out.ipynb
            """
        )

        dim_product = BashOperator(
            task_id="dim_product",
            bash_command="""
            mkdir -p /opt/airflow/notebooks/output && \
            papermill \
            /opt/airflow/notebooks/05_products_batch_dimension.ipynb \
            /opt/airflow/notebooks/output/05_products_out.ipynb
            """
        )

        dim_seller = BashOperator(
            task_id="dim_seller",
            bash_command="""
            mkdir -p /opt/airflow/notebooks/output && \
            papermill \
            /opt/airflow/notebooks/06_sellers_batch_dimension.ipynb \
            /opt/airflow/notebooks/output/06_sellers_out.ipynb
            """
        )

    # -----------------------
    # 4. Facts
    # -----------------------
    with TaskGroup("facts") as facts:

        fact_sales = BashOperator(
            task_id="fact_sales",
            bash_command="""
            mkdir -p /opt/airflow/notebooks/output && \
            papermill \
            /opt/airflow/notebooks/09_fact_sales_build.ipynb \
            /opt/airflow/notebooks/output/09_fact_out.ipynb
            """
        )

        fact_sales_enriched = BashOperator(
            task_id="fact_sales_enriched",
            bash_command="""
            mkdir -p /opt/airflow/notebooks/output && \
            papermill \
            /opt/airflow/notebooks/12_fact_sales_with_payments.ipynb \
            /opt/airflow/notebooks/output/12_fact_enriched_out.ipynb
            """
        )

        fact_sales >> fact_sales_enriched

    # -----------------------
    # 5. Analytics Views
    # -----------------------
    views = BashOperator(
        task_id="build_views",
        bash_command="python /opt/airflow/scripts/airflow_run_views_sql.py ",
    )

    # -----------------------
    # FLOW
    # -----------------------
    init_topics >> producers >> dimensions >> facts >> views