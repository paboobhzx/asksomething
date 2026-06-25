#!/usr/bin/env bash
set -euo pipefail

ENV="${1:-prod}"
BUCKET="${BUCKET:-$(terraform -chdir="infra/environments/${ENV}" output -raw frontend_bucket_name)}"
DIST_ID="${DIST_ID:-$(terraform -chdir="infra/environments/${ENV}" output -raw frontend_distribution_id)}"
API_URL="${API_URL:-$(terraform -chdir="infra/environments/${ENV}" output -raw api_invoke_url)}"

cd app/frontend
printf 'VITE_API_BASE_URL=%s\n' "${API_URL}" > .env.production
npm install
npm run build

aws s3 sync dist/ "s3://${BUCKET}/" --delete --exclude "index.html" --cache-control "public, max-age=31536000, immutable"
aws s3 cp dist/index.html "s3://${BUCKET}/index.html" --cache-control "no-cache, no-store, must-revalidate"
aws cloudfront create-invalidation --distribution-id "${DIST_ID}" --paths "/*"
