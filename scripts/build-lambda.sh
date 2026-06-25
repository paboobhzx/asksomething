#!/usr/bin/env bash
set -euo pipefail

SRC_DIR="${1:?source dir required}"
ZIP_PATH="${2:?zip path required}"

rm -rf /tmp/asksomething-lambda-build
mkdir -p /tmp/asksomething-lambda-build
python3 -m pip install -r "${SRC_DIR}/requirements.txt" -t /tmp/asksomething-lambda-build >/dev/null
cp -R "${SRC_DIR}/." /tmp/asksomething-lambda-build/
cd /tmp/asksomething-lambda-build
zip -qr "${ZIP_PATH}" .

