#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
cd "${REPO_ROOT}"

DB_CONTAINER="olist-postgres"
DB_USER="postgres"
DB_NAME="olist_dw"

for file in sql/dml/*.sql; do
  echo "Running $file ..."
  docker exec -i "$DB_CONTAINER" psql -U "$DB_USER" -d "$DB_NAME" < "$file"
  echo
done

echo "All DML files executed successfully."
