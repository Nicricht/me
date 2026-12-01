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
docker compose up -d --no-build --force-recreate --wait --wait-timeout 360 auth-service academic-service guidance-service notification-service analytics-service import-service
docker compose up -d --no-build --wait --wait-timeout 360
check_history | tee artifacts/migrations-restart.txt
after="$(sql "SELECT COUNT(*) FROM authdb.users WHERE email LIKE 'ep02-gateway-%@example.test'")"
test "$before" = "$after"
printf 'Usuarios persistidos después del reinicio: %s\n' "$after" | tee artifacts/persistence-restart.txt
# Esperar la convergencia de Eureka y exigir tres respuestas consecutivas válidas.
consecutive=0
deadline=$((SECONDS + 120))
while (( SECONDS < deadline )); do
  status="$(curl -sS --connect-timeout 2 --max-time 5 -o artifacts/catalog-after-restart.json -w '%{http_code}' http://127.0.0.1:8080/api/ofertas)" || status=000
  if [ "$status" = 200 ] && jq -e 'type == "array" and length > 0' artifacts/catalog-after-restart.json >/dev/null; then
    consecutive=$((consecutive + 1))
    if [ "$consecutive" -eq 3 ]; then
      echo "[OK] Catálogo por Gateway operativo después del reinicio" | tee -a artifacts/persistence-restart.txt
      break
    fi
  else
    consecutive=0
    echo "Esperando enrutamiento Gateway: HTTP $status"
  fi
  sleep 3
done
if [ "$consecutive" -ne 3 ]; then
  docker compose logs --tail 100 api-gateway discovery-server academic-service >&2
  exit 1
fi

# Todas las rutas deben volver a funcionar, no solo el catálogo.
for service in auth academic guidance notification analytics import; do
  curl -fsS --connect-timeout 5 --max-time 20 "http://127.0.0.1:8080/openapi/$service" |
    jq -e '.openapi and (.paths | type == "object" and length > 0)' >/dev/null
  printf '[OK] Gateway -> %s después de recrear contenedores\n' "$service"
done
