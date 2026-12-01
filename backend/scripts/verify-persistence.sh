#!/usr/bin/env bash
set -euo pipefail
# Solo para la copia de pruebas de me; no ejecuta cambios en servidores externos.
test "${GITHUB_REPOSITORY:-}" = Nicricht/me
mkdir -p artifacts
sql() {
  docker compose exec -T mysql sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" -Nse "$1"' _ "$1"
}
check_history() {
  for db in authdb academicdb guidancedb notificationdb analyticsdb importdb; do
    test "$(sql "SELECT COUNT(*) FROM ${db}.flyway_schema_history WHERE version='1' AND type='SQL' AND success=1")" = 1
    test "$(sql "SELECT COUNT(*) FROM ${db}.flyway_schema_history WHERE success=0")" = 0
    printf '%s: migración inicial aplicada una sola vez\n' "$db"
  done
}
check_history | tee artifacts/migrations-initial.txt
# La cuenta de prueba ya fue creada por el smoke. Comprobar que sigue ahí después del reinicio.
before="$(sql "SELECT COUNT(*) FROM authdb.users WHERE email LIKE 'ep02-gateway-%@example.test'")"
test "$before" -ge 1
docker compose --profile scale stop analytics-replica
docker compose restart auth-service academic-service guidance-service notification-service analytics-service import-service
docker compose up -d --no-build --wait --wait-timeout 360
check_history | tee artifacts/migrations-restart.txt
after="$(sql "SELECT COUNT(*) FROM authdb.users WHERE email LIKE 'ep02-gateway-%@example.test'")"
test "$before" = "$after"
printf 'Usuarios persistidos después del reinicio: %s\n' "$after" | tee artifacts/persistence-restart.txt
curl -fsS --connect-timeout 5 --max-time 30 http://localhost:8080/api/ofertas | jq -e 'type == "array" and length > 0' >/dev/null
