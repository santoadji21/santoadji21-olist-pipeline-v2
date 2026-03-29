#!/usr/bin/env bash
set -euo pipefail
shopt -s extglob

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
output_zip="${1:-${root_dir}/olist-pipeline-v2.zip}"

if ! command -v zip >/dev/null 2>&1; then
  echo "zip command not found. Please install zip." >&2
  exit 1
fi

# Build exclude patterns from .gitignore
exclude_args=("-x" ".git/*" ".git/**" ".git")

if [[ -f "${root_dir}/.gitignore" ]]; then
  while IFS= read -r line || [[ -n "$line" ]]; do
    # trim leading/trailing whitespace
    pattern="${line##+([[:space:]])}"
    pattern="${pattern%%+([[:space:]])}"

    # skip comments and empty lines
    [[ -z "$pattern" ]] && continue
    [[ "$pattern" == \#* ]] && continue

    # skip negate patterns (not supported here)
    if [[ "$pattern" == \!* ]]; then
      continue
    fi

    # Convert .gitignore-like patterns to zip exclude globs
    if [[ "$pattern" == */ ]]; then
      # directory pattern
      exclude_args+=("-x" "${pattern}*" "${pattern}**")
    else
      # file or glob pattern
      exclude_args+=("-x" "${pattern}")
      exclude_args+=("-x" "*/${pattern}")
    fi
  done < "${root_dir}/.gitignore"
fi

# Create the zip
(
  cd "$root_dir"
  rm -f "$output_zip"
  zip -r "$output_zip" . "${exclude_args[@]}"
)

echo "Created: ${output_zip}"
