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
logger = logging.getLogger("order_items_producer")


def get_config() -> Dict[str, Any]:
    data_path = os.getenv("DATA_PATH")
    if not data_path:
        raise ValueError("DATA_PATH environment variable is not set")

    return {
        "topic": os.getenv("KAFKA_TOPIC_ORDER_ITEMS", "olist.order_items"),
        "bootstrap_servers": os.getenv("KAFKA_BOOTSTRAP_SERVERS", "kafka:9092"),
        "csv_path": Path(data_path) / "raw" / "olist_order_items_dataset.csv",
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


def load_order_items(csv_path: Path) -> List[Dict[str, Any]]:
    if not csv_path.exists():
        raise FileNotFoundError(f"Order items CSV not found: {csv_path}")

    logger.info("Loading order items from %s", csv_path)
    df = pd.read_csv(csv_path)

    if "shipping_limit_date" in df.columns:
        df["shipping_limit_date"] = pd.to_datetime(
            df["shipping_limit_date"], errors="coerce"
        )
        df = df.sort_values(["shipping_limit_date", "order_id"], ascending=True)

    records: List[Dict[str, Any]] = []
    seen_keys: set[tuple[str, int]] = set()

    for _, row in df.iterrows():
        order_id = clean_value(row.get("order_id"))
        order_item_id = clean_value(row.get("order_item_id"))
        product_id = clean_value(row.get("product_id"))
        seller_id = clean_value(row.get("seller_id"))
        price = clean_value(row.get("price"))
        freight_value = clean_value(row.get("freight_value"))

        if (
            not order_id
            or order_item_id is None
            or not product_id
            or not seller_id
            or price is None
            or freight_value is None
        ):
            continue

        key = (str(order_id), int(order_item_id))
        if key in seen_keys:
            continue
        seen_keys.add(key)

        if float(price) < 0 or float(freight_value) < 0:
            continue

        record = {
            "order_id": str(order_id),
            "order_item_id": int(order_item_id),
            "product_id": str(product_id),
            "seller_id": str(seller_id),
            "shipping_limit_date": normalize_timestamp(row.get("shipping_limit_date")),
            "price": float(price),
            "freight_value": float(freight_value),
        }
        records.append(record)

    logger.info("Prepared %s valid order item records", len(records))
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
        message_key = f"{record['order_id']}_{record['order_item_id']}"

        future = producer.send(
            topic,
            key=message_key,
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
    logger.info("Order items producer config: %s", config)

    records = load_order_items(config["csv_path"])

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