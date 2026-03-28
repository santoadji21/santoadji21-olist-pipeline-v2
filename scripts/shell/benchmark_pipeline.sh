#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
cd "${REPO_ROOT}"

COMPOSE_CMD="${COMPOSE_CMD:-docker compose}"
DAG_ID="${DAG_ID:-olist_pipeline_v3}"
FINAL_TABLE="${FINAL_TABLE:-warehouse.fact_sales_enriched}"
MIN_ROWS="${MIN_ROWS:-100000}"
MAX_SECONDS="${MAX_SECONDS:-600}"
POLL_INTERVAL="${POLL_INTERVAL:-15}"
RUN_ID="${RUN_ID:-benchmark_$(date +%Y%m%dT%H%M%S)}"

require_service() {
  local service="$1"
  if [[ -z "$(${COMPOSE_CMD} ps -q "${service}")" ]]; then
    echo "[ERROR] Service '${service}' is not running. Start the stack with 'make up' first."
    exit 1
  fi
}

get_dag_state() {
  ${COMPOSE_CMD} exec -T postgres psql -U postgres -d olist_dw -t -A -c \
    "SELECT COALESCE(state, '')
     FROM dag_run
     WHERE dag_id = '${DAG_ID}'
       AND run_id = '${RUN_ID}'
     ORDER BY execution_date DESC
     LIMIT 1;" | tr -d '[:space:]'
}

get_row_count() {
  ${COMPOSE_CMD} exec -T postgres psql -U postgres -d olist_dw -t -A -c "SELECT COUNT(*) FROM ${FINAL_TABLE};" | tr -d '[:space:]'
}

format_duration() {
  local total_seconds="$1"
  printf "%02dm %02ds" "$((total_seconds / 60))" "$((total_seconds % 60))"
}

require_service "airflow-webserver"
require_service "postgres"

echo "[INFO] Benchmark configuration"
echo "       DAG_ID=${DAG_ID}"
echo "       RUN_ID=${RUN_ID}"
echo "       FINAL_TABLE=${FINAL_TABLE}"
echo "       MIN_ROWS=${MIN_ROWS}"
echo "       MAX_SECONDS=${MAX_SECONDS}"
echo "       POLL_INTERVAL=${POLL_INTERVAL}"

echo "[INFO] Triggering DAG '${DAG_ID}'..."
${COMPOSE_CMD} exec -T airflow-webserver airflow dags trigger --run-id "${RUN_ID}" "${DAG_ID}" >/dev/null 2>/dev/null

start_ts="$(date +%s)"
state="running"

while true; do
  sleep "${POLL_INTERVAL}"
  state="$(get_dag_state || true)"

  if [[ -z "${state}" ]]; then
    echo "[INFO] DAG run not visible in metadata yet; continuing to poll..."
    continue
  fi

  now_ts="$(date +%s)"
  elapsed="$((now_ts - start_ts))"
  echo "[INFO] Current DAG state: ${state} | elapsed=$(format_duration "${elapsed}")"

  case "${state}" in
    success|failed)
      break
      ;;
  esac
done

end_ts="$(date +%s)"
elapsed="$((end_ts - start_ts))"
row_count="$(get_row_count)"

if [[ ! "${row_count}" =~ ^[0-9]+$ ]]; then
  echo "[ERROR] Could not read a numeric row count from ${FINAL_TABLE}. Got: '${row_count}'"
  exit 1
fi

pass_runtime="FAIL"
pass_rows="FAIL"
overall="FAIL"

if (( elapsed <= MAX_SECONDS )); then
  pass_runtime="PASS"
fi

if (( row_count >= MIN_ROWS )); then
  pass_rows="PASS"
fi

if [[ "${state}" == "success" && "${pass_runtime}" == "PASS" && "${pass_rows}" == "PASS" ]]; then
  overall="PASS"
fi

echo
echo "Benchmark Summary"
echo "-----------------"
echo "DAG ID          : ${DAG_ID}"
echo "Run ID          : ${RUN_ID}"
echo "Final table     : ${FINAL_TABLE}"
echo "DAG state       : ${state}"
echo "Elapsed time    : $(format_duration "${elapsed}") (${elapsed}s)"
echo "Final row count : ${row_count}"
echo "Row target      : ${MIN_ROWS} -> ${pass_rows}"
echo "Time target     : ${MAX_SECONDS}s -> ${pass_runtime}"
echo "Overall result  : ${overall}"

if [[ "${overall}" != "PASS" ]]; then
  exit 1
fi
