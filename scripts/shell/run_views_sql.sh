#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
cd "${REPO_ROOT}"

DB_CONTAINER="olist-postgres"
DB_USER="postgres"
DB_NAME="olist_dw"

docker exec -i "$DB_CONTAINER" psql -U "$DB_USER" -d "$DB_NAME" <<'SQL'
CREATE SCHEMA IF NOT EXISTS analytics;
SQL

for file in sql/views/*.sql; do
  echo "Running $file ..."
  docker exec -i "$DB_CONTAINER" psql -U "$DB_USER" -d "$DB_NAME" < "$file"
  echo
done

echo "All analytics views executed successfully."
