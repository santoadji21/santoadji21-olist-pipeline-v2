#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
ENV_FILE="${REPO_ROOT}/.env"

AIRFLOW_UID_VALUE="$(id -u)"

cat > "${ENV_FILE}" <<EOF
AIRFLOW_UID=${AIRFLOW_UID_VALUE}
EOF

echo "Wrote ${ENV_FILE} with AIRFLOW_UID=${AIRFLOW_UID_VALUE}"
