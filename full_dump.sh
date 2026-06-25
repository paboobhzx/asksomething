#!/usr/bin/env bash
set -euo pipefail

ROOT="$(pwd)"
TS="$(date +%Y-%m-%d_%H-%M-%S)"

APP_OUT="$ROOT/asksomething_dump_app_${TS}.txt"
INFRA_OUT="$ROOT/asksomething_dump_infrastructure_${TS}.txt"
DOCS_OUT="$ROOT/asksomething_dump_docs_${TS}.txt"
CONFIGS_OUT="$ROOT/asksomething_dump_configs_${TS}.txt"

SEP="################################################################################"

dump_file() {
  local file="$1"
  local out="$2"

  [ -f "$file" ] || return 0

  {
    echo "$SEP"
    echo "FILE: ${file#$ROOT/}"
    echo "LOCATION: $file"
    echo "$SEP"
    echo
    cat "$file"
    echo
    echo
  } >> "$out"
}

header() {
  local title="$1"
  local out="$2"

  {
    echo "ASKSOMETHING DUMP - $title"
    echo "Generated: $(date)"
    echo "Root: $ROOT"
    echo
  } > "$out"
}

count_entries() {
  grep -c '^FILE: ' "$1" 2>/dev/null || echo 0
}

prune_expr=(
  -path "*/.git"
  -o -path "*/node_modules"
  -o -path "*/dist"
  -o -path "*/coverage"
  -o -path "*/.next"
  -o -path "*/.vite"
  -o -path "*/playwright-report"
  -o -path "*/test-results"
  -o -path "*/.terraform"
  -o -path "*/.terragrunt-cache"
  -o -path "*/.build"
  -o -path "*/.pytest_cache"
  -o -path "*/.mypy_cache"
  -o -path "*/.ruff_cache"
  -o -path "*/__pycache__"
  -o -path "*/.venv"
  -o -path "*/venv"
)

echo "Starting asksomething dump..."
echo "  app        : $APP_OUT"
echo "  infra      : $INFRA_OUT"
echo "  docs       : $DOCS_OUT"
echo "  configs    : $CONFIGS_OUT"
echo

header "APPLICATION" "$APP_OUT"
if [ -d "$ROOT/app" ]; then
  find "$ROOT/app" \
    \( "${prune_expr[@]}" \) -prune -o \
    -type f \( \
      -name "*.py" -o -name "*.js" -o -name "*.jsx" -o -name "*.ts" -o -name "*.tsx" -o \
      -name "*.css" -o -name "*.html" -o -name "*.json" -o -name "*.svg" -o \
      -name "requirements*.txt" -o -name "pyproject.toml" -o -name "package.json" -o \
      -name "package-lock.json" -o -name "vite.config.*" -o -name "playwright.config.*" -o \
      -name "tsconfig.json" -o -name ".env.example" \
    \) -print | sort | while read -r file; do
      dump_file "$file" "$APP_OUT"
    done
fi

header "INFRASTRUCTURE" "$INFRA_OUT"
if [ -d "$ROOT/infra" ]; then
  find "$ROOT/infra" \
    \( "${prune_expr[@]}" \) -prune -o \
    -type f \( \
      -name "*.tf" -o -name "*.tfvars" -o -name "*.tfvars.example" -o -name "*.hcl" -o \
      -name "*.md" \
    \) -print | sort | while read -r file; do
      dump_file "$file" "$INFRA_OUT"
    done
fi

header "DOCUMENTATION" "$DOCS_OUT"
for path in \
  "$ROOT/README.md" \
  "$ROOT/AGENTS.md" \
  "$ROOT/instructions-general.md" \
  "$ROOT/public/instructions-general.md" \
  "$ROOT/bootstrap/README.md" \
  "$ROOT/docs" \
  "$ROOT/memory"
do
  if [ -d "$path" ]; then
    find "$path" \
      \( "${prune_expr[@]}" \) -prune -o \
      -type f \( -name "*.md" -o -name "*.mdx" \) \
      -print | sort | while read -r file; do
        dump_file "$file" "$DOCS_OUT"
      done
  elif [ -f "$path" ]; then
    dump_file "$path" "$DOCS_OUT"
  fi
done

header "CONFIGS AND SCRIPTS" "$CONFIGS_OUT"
for path in \
  "$ROOT/.github" \
  "$ROOT/scripts" \
  "$ROOT/.editorconfig" \
  "$ROOT/.gitignore" \
  "$ROOT/.pre-commit-config.yaml" \
  "$ROOT/full_dump.sh"
do
  if [ -d "$path" ]; then
    find "$path" \
      \( "${prune_expr[@]}" \) -prune -o \
      -type f \( -name "*.yml" -o -name "*.yaml" -o -name "*.sh" -o -name "*.json" -o -name "*.md" \) \
      -print | sort | while read -r file; do
        dump_file "$file" "$CONFIGS_OUT"
      done
  elif [ -f "$path" ]; then
    dump_file "$path" "$CONFIGS_OUT"
  fi
done

echo "Dump complete."
echo "Generated files:"
ls -lh "$APP_OUT" "$INFRA_OUT" "$DOCS_OUT" "$CONFIGS_OUT"

APP_COUNT=$(count_entries "$APP_OUT")
INFRA_COUNT=$(count_entries "$INFRA_OUT")
DOCS_COUNT=$(count_entries "$DOCS_OUT")
CFG_COUNT=$(count_entries "$CONFIGS_OUT")

echo
echo "Entries per dump:"
printf "  app          : %s\n" "$APP_COUNT"
printf "  infrastructure: %s\n" "$INFRA_COUNT"
printf "  docs         : %s\n" "$DOCS_COUNT"
printf "  configs      : %s\n" "$CFG_COUNT"

WARN=0
[ "$APP_COUNT" = "0" ] && { echo "WARN: application dump is empty."; WARN=1; }
[ "$INFRA_COUNT" = "0" ] && { echo "WARN: infrastructure dump is empty."; WARN=1; }
[ "$DOCS_COUNT" = "0" ] && { echo "WARN: documentation dump is empty."; WARN=1; }
[ "$CFG_COUNT" = "0" ] && { echo "WARN: configs dump is empty."; WARN=1; }

if [ "$WARN" = "1" ]; then
  echo
  echo "One or more dumps are empty. Run this from the asksomething repo root."
  exit 1
fi
