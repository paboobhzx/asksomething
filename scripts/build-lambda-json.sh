#!/usr/bin/env bash
set -euo pipefail

input="$(cat)"
function_name="$(printf '%s' "$input" | jq -r '.function_name')"
source_dir="$(printf '%s' "$input" | jq -r '.source_dir')"

safe_name="${function_name//\//-}"
zip_path="/tmp/asksomething-lambda-${safe_name}.zip"

bash "$(dirname "$0")/build-lambda.sh" "$source_dir" "$zip_path" >/dev/null

printf '{"zip_path":"%s"}\n' "$zip_path"
