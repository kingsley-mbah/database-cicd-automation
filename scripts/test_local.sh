#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
command -v docker >/dev/null
docker compose version >/dev/null
# Random project and credential; no ports published; no persistent test secrets.
set +x
export LAB_DB_PASSWORD="$(python -c 'import secrets; print(secrets.token_hex(24))')"
project="dbcicd-$(python -c 'import secrets; print(secrets.token_hex(6))')"
dc=(docker compose -p "$project" -f compose.yaml)
cleanup() {
  "${dc[@]}" down -v --remove-orphans
}
trap cleanup EXIT
mkdir -p results
"${dc[@]}" up -d --wait postgres
"${dc[@]}" run --rm liquibase validate
"${dc[@]}" run --rm liquibase update-sql > results/update-preview.sql
"${dc[@]}" run --rm liquibase update
"${dc[@]}" exec -T postgres psql -U postgres -d cicd_lab -v ON_ERROR_STOP=1 < tests/smoke.sql
# Repeating an update should not duplicate the changelog history.
"${dc[@]}" run --rm liquibase update
"${dc[@]}" exec -T postgres psql -U postgres -d cicd_lab -v ON_ERROR_STOP=1 < tests/smoke.sql
"${dc[@]}" run --rm liquibase rollback-count-sql --count=1 > results/rollback-preview.sql
# This rollback test is restricted to the isolated disposable database.
"${dc[@]}" run --rm liquibase rollback-count --count=1
"${dc[@]}" exec -T postgres psql -U postgres -d cicd_lab -v ON_ERROR_STOP=1 < tests/verify_rollback.sql
"${dc[@]}" run --rm liquibase update
"${dc[@]}" exec -T postgres psql -U postgres -d cicd_lab -v ON_ERROR_STOP=1 < tests/smoke.sql
echo 'Disposable schema update, retry, rollback and reapply checks completed.'
