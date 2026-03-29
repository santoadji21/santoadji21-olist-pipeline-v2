.PHONY: help up down restart logs ps build clean db-shell postgres-logs kafka-logs init-topics init-airflow dml run-dml view run-view init-metabase init-python-jobs benchmark

COMPOSE=docker compose
SHELL_SCRIPTS_DIR=./scripts/shell

help:
	@echo "Available commands:"
	@echo "  make up            - Start all services in detached mode"
	@echo "  make down          - Stop all services"
	@echo "  make restart       - Restart all services"
	@echo "  make build         - Build/rebuild services"
	@echo "  make logs          - Show logs for all services"
	@echo "  make ps            - Show running containers"
	@echo "  make clean         - Stop services and remove volumes"
	@echo "  make db-shell      - Open PostgreSQL shell"
	@echo "  make postgres-logs - Show PostgreSQL logs"
	@echo "  make kafka-logs    - Show Kafka logs"
	@echo "  make init-topics   - Create Kafka topics"
	@echo "  make init-airflow  - Initialize Airflow"
	@echo "  make dml           - Generate sample DML query files"
	@echo "  make run-dml       - Execute DML query files against PostgreSQL"
	@echo "  make view          - Generate analytics view SQL files"
	@echo "  make run-view      - Execute analytics view SQL files"
	@echo "  make init-metabase - Generate Metabase query files"
	@echo "  make init-python-jobs - Ensure Python job package folders exist"
	@echo "  make benchmark     - Run an end-to-end DAG benchmark against row/time targets"

up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) down

restart:
	$(COMPOSE) down
	$(COMPOSE) up -d

build:
	$(COMPOSE) build

logs:
	$(COMPOSE) logs -f

ps:
	$(COMPOSE) ps

clean:
	$(COMPOSE) down -v

db-shell:
	$(COMPOSE) exec postgres psql -U postgres -d olist_dw

postgres-logs:
	$(COMPOSE) logs -f postgres

kafka-logs:
	$(COMPOSE) logs -f kafka

init-topics:
	$(COMPOSE) exec kafka kafka-topics --create --if-not-exists --topic olist.orders --bootstrap-server kafka:9092 --partitions 1 --replication-factor 1
	$(COMPOSE) exec kafka kafka-topics --create --if-not-exists --topic olist.order_items --bootstrap-server kafka:9092 --partitions 1 --replication-factor 1
	$(COMPOSE) exec kafka kafka-topics --create --if-not-exists --topic olist.payments --bootstrap-server kafka:9092 --partitions 1 --replication-factor 1
	$(COMPOSE) exec kafka kafka-topics --create --if-not-exists --topic olist.reviews --bootstrap-server kafka:9092 --partitions 1 --replication-factor 1

init-airflow:
	mkdir -p ./dags ./logs ./plugins ./config && \
	chmod +x $(SHELL_SCRIPTS_DIR)/init_airflow.sh
	$(SHELL_SCRIPTS_DIR)/init_airflow.sh
	$(COMPOSE) run --rm airflow-init

zip:
	chmod +x $(SHELL_SCRIPTS_DIR)/make_zip.sh
	$(SHELL_SCRIPTS_DIR)/make_zip.sh
	
dml:
	chmod +x $(SHELL_SCRIPTS_DIR)/init_dml_sql.sh
	$(SHELL_SCRIPTS_DIR)/init_dml_sql.sh

run-dml:
	chmod +x $(SHELL_SCRIPTS_DIR)/run_dml_sql.sh
	$(SHELL_SCRIPTS_DIR)/run_dml_sql.sh

views:
	chmod +x $(SHELL_SCRIPTS_DIR)/init_views_sql.sh
	$(SHELL_SCRIPTS_DIR)/init_views_sql.sh

run-views:
	chmod +x $(SHELL_SCRIPTS_DIR)/run_views_sql.sh
	$(SHELL_SCRIPTS_DIR)/run_views_sql.sh

init-metabase:
	chmod +x $(SHELL_SCRIPTS_DIR)/init_metabase_queries.sh
	$(SHELL_SCRIPTS_DIR)/init_metabase_queries.sh
	
init-python-jobs:
	chmod +x $(SHELL_SCRIPTS_DIR)/init_python_jobs.sh
	$(SHELL_SCRIPTS_DIR)/init_python_jobs.sh

benchmark:
	chmod +x $(SHELL_SCRIPTS_DIR)/benchmark_pipeline.sh
	$(SHELL_SCRIPTS_DIR)/benchmark_pipeline.sh
