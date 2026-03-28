#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
cd "${REPO_ROOT}"

mkdir -p \
  scripts/common \
  scripts/producer \
  scripts/consumer \
  scripts/batch \
  scripts/warehouse \
  scripts/sql

touch \
  scripts/common/__init__.py \
  scripts/producer/__init__.py \
  scripts/consumer/__init__.py \
  scripts/batch/__init__.py \
  scripts/warehouse/__init__.py \
  scripts/sql/__init__.py

echo "Python job structure created."
