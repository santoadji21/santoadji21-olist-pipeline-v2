from datetime import datetime
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.bash import BashOperator

from kafka.admin import KafkaAdminClient, NewTopic


default_args = {
    "owner": "aji",
    "retries": 1,
}


def create_kafka_topics():
    admin = KafkaAdminClient(
        bootstrap_servers="kafka:9092",
        client_id="airflow-topic-init"
    )

    topics = [
        NewTopic(name="olist.orders", num_partitions=1, replication_factor=1),
        NewTopic(name="olist.order_items", num_partitions=1, replication_factor=1),
        NewTopic(name="olist.payments", num_partitions=1, replication_factor=1),
        NewTopic(name="olist.reviews", num_partitions=1, replication_factor=1),
    ]

    existing_topics = set(admin.list_topics())

    topics_to_create = [
        topic for topic in topics
        if topic.name not in existing_topics
    ]

    if topics_to_create:
        admin.create_topics(new_topics=topics_to_create, validate_only=False)
        print("Created topics:", [t.name for t in topics_to_create])
    else:
        print("All topics already exist.")

    admin.close()


with DAG(
    dag_id="olist_pipeline",
    default_args=default_args,
    start_date=datetime(2026, 3, 19),
    schedule_interval=None,
    catchup=False,
) as dag:

    init_topics = PythonOperator(
        task_id="init_topics",
        python_callable=create_kafka_topics,
    )

    dim_customer = BashOperator(
        task_id="dim_customer",
        bash_command="""
        papermill \
        /opt/airflow/notebooks/04_customers_batch_dimension.ipynb \
        /opt/airflow/notebooks/output/04_customers_batch_dimension_output.ipynb
        """,
    )

    fact_sales = BashOperator(
        task_id="fact_sales",
        bash_command="""
        papermill \
        /opt/airflow/notebooks/09_fact_sales_build.ipynb \
        /opt/airflow/notebooks/output/09_fact_sales_build_output.ipynb
        """,
    )

    init_topics >> dim_customer >> fact_sales