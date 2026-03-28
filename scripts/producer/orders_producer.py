import json
import logging
import os
import time
from pathlib import Path
from typing import Any, Dict, List, Optional

import pandas as pd
from kafka import KafkaProducer

logging.basicConfig(
    level=os.getenv("LOG_LEVEL", "INFO"),
    format="%(asctime)s | %(levelname)s | %(name)s | %(message)s",
)
logger = logging.getLogger("orders_producer")


def get_config() -> Dict[str, Any]:
    data_path = os.getenv("DATA_PATH")
    if not data_path:
        raise ValueError("DATA_PATH environment variable is not set")

    return {
        "topic": os.getenv("KAFKA_TOPIC_ORDERS", "olist.orders"),
        "bootstrap_servers": os.getenv("KAFKA_BOOTSTRAP_SERVERS", "kafka:9092"),
        "csv_path": Path(data_path) / "raw" / "olist_orders_dataset.csv",
        "sleep_seconds": float(os.getenv("PRODUCER_SLEEP_SECONDS", "0")),
        "sample_only": os.getenv("PRODUCER_SAMPLE_ONLY", "false").lower() == "true",
        "sample_size": int(os.getenv("PRODUCER_SAMPLE_SIZE", "100")),
    }


def clean_value(value: Any) -> Any:
    if pd.isna(value):
        return None
    return value


def normalize_timestamp(value: Any) -> Optional[str]:
    if value is None or pd.isna(value):
        return None

    ts = pd.to_datetime(value, errors="coerce")
    if pd.isna(ts):
        return None

    return ts.isoformat()


def load_orders(csv_path: Path) -> List[Dict[str, Any]]:
    if not csv_path.exists():
        raise FileNotFoundError(f"Orders CSV not found: {csv_path}")

    logger.info("Loading orders from %s", csv_path)
    df = pd.read_csv(csv_path)

    if "order_purchase_timestamp" in df.columns:
        df["order_purchase_timestamp"] = pd.to_datetime(
            df["order_purchase_timestamp"], errors="coerce"
        )
        df = df.sort_values("order_purchase_timestamp", ascending=True)

    records: List[Dict[str, Any]] = []

    for _, row in df.iterrows():
        order_id = clean_value(row.get("order_id"))
        customer_id = clean_value(row.get("customer_id"))

        if not order_id or not customer_id:
            continue

        record = {
            "order_id": order_id,
            "customer_id": customer_id,
            "order_status": clean_value(row.get("order_status")),
            "order_purchase_timestamp": normalize_timestamp(
                row.get("order_purchase_timestamp")
            ),
            "order_approved_at": normalize_timestamp(row.get("order_approved_at")),
            "order_delivered_carrier_date": normalize_timestamp(
                row.get("order_delivered_carrier_date")
            ),
            "order_delivered_customer_date": normalize_timestamp(
                row.get("order_delivered_customer_date")
            ),
            "order_estimated_delivery_date": normalize_timestamp(
                row.get("order_estimated_delivery_date")
            ),
        }
        records.append(record)

    logger.info("Prepared %s valid order records", len(records))
    return records


def create_producer(bootstrap_servers: str) -> KafkaProducer:
    logger.info("Connecting producer to Kafka: %s", bootstrap_servers)
    producer = KafkaProducer(
        bootstrap_servers=[bootstrap_servers],
        value_serializer=lambda v: json.dumps(v).encode("utf-8"),
        key_serializer=lambda v: v.encode("utf-8") if v else None,
        acks="all",
        retries=5,
        request_timeout_ms=30000,
        max_block_ms=30000,
    )

    if not producer.bootstrap_connected():
        raise ConnectionError(
            f"Producer failed to connect to Kafka at {bootstrap_servers}"
        )

    logger.info("Kafka producer connected")
    return producer


def send_records(
    producer: KafkaProducer,
    topic: str,
    records: List[Dict[str, Any]],
    sleep_seconds: float = 0.0,
) -> int:
    sent_count = 0

    for idx, record in enumerate(records, start=1):
        order_id = record["order_id"]

        future = producer.send(
            topic,
            key=order_id,
            value=record,
        )
        future.get(timeout=30)
        sent_count += 1

        if idx % 5000 == 0:
            producer.flush()
            logger.info("Sent %s records", idx)

        if sleep_seconds > 0:
            time.sleep(sleep_seconds)

    producer.flush()
    logger.info("Finished sending %s records to topic %s", sent_count, topic)
    return sent_count


def main() -> None:
    config = get_config()
    logger.info("Orders producer config: %s", config)

    records = load_orders(config["csv_path"])

    if config["sample_only"]:
        records = records[: config["sample_size"]]
        logger.info("Sample mode enabled, sending %s records", len(records))

    producer = create_producer(config["bootstrap_servers"])

    try:
        send_records(
            producer=producer,
            topic=config["topic"],
            records=records,
            sleep_seconds=config["sleep_seconds"],
        )
    finally:
        producer.close()
        logger.info("Producer closed")


if __name__ == "__main__":
    main()