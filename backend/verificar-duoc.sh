#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
: "${EDUBIO_DEMO_PASSWORD:?Define la clave local usada en iniciar-duoc.sh}"
base=http://127.0.0.1:8080
login() {
  jq -nc --arg e "$1" --arg p "$EDUBIO_DEMO_PASSWORD" '{email:$e,password:$p}' |
    curl -fsS --max-time 20 -H 'Content-Type: application/json' --data-binary @- "$base/api/auth/login" | jq -er '.token'
}
admin="$(login admin@duoc.cl)"
student="$(login estudiante@duoc.cl)"
id=""
cleanup() {
  if [[ -n "$id" ]]; then
    curl -fsS --max-time 20 -X DELETE -H "Authorization: Bearer $admin" "$base/api/ofertas/$id" >/dev/null || echo "No se pudo limpiar la oferta de prueba $id" >&2
  fi
}
trap cleanup EXIT
sede="$(curl -fsS --max-time 20 "$base/api/sedes" | jq -er '.[0].id')"
name="Prueba automatizada Duoc $(date +%s)-$RANDOM"
payload="$(jq -nc --arg name "$name" --argjson sede "$sede" '{carrera:$name,modalidad:"Presencial",jornada:"Diurno",arancel:1000000,matricula:100000,sedeId:$sede}')"
test "$(curl -sS --max-time 20 -o /dev/null -w '%{http_code}' -H 'Content-Type: application/json' -d "$payload" "$base/api/ofertas")" = 401
test "$(curl -sS --max-time 20 -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $student" -H 'Content-Type: application/json' -d "$payload" "$base/api/ofertas")" = 403
response="$(mktemp)"
trap 'rm -f "$response"; cleanup' EXIT
status="$(curl -sS --max-time 20 -o "$response" -w '%{http_code}' -H "Authorization: Bearer $admin" -H 'Content-Type: application/json' -d "$payload" "$base/api/ofertas")"
test "$status" = 201
id="$(jq -er '.id' "$response")"
curl -fsS --max-time 20 "$base/api/ofertas/$id" | jq -e --arg n "$name" '.carrera == $n and .arancel == 1000000' >/dev/null
updated="$(jq '.arancel = 1200000' <<<"$payload")"
test "$(curl -sS --max-time 20 -o "$response" -w '%{http_code}' -X PUT -H "Authorization: Bearer $admin" -H 'Content-Type: application/json' -d "$updated" "$base/api/ofertas/$id")" = 200
curl -fsS --max-time 20 "$base/api/ofertas/$id" | jq -e '.arancel == 1200000' >/dev/null
curl -fsS --max-time 20 "http://127.0.0.1:8088/api/ofertas/$id" | jq -e '.arancel == 1200000' >/dev/null
test "$(curl -sS --max-time 20 -o /dev/null -w '%{http_code}' -X DELETE -H "Authorization: Bearer $admin" "$base/api/ofertas/$id")" = 204
deleted="$id"
id=""
test "$(curl -sS --max-time 20 -o /dev/null -w '%{http_code}' "$base/api/ofertas/$deleted")" = 404
for db in authdb academicdb guidancedb notificationdb analyticsdb importdb; do
  test "$(docker compose exec -T mysql sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" -Nse "$1"' _ "SELECT COUNT(*) FROM $db.flyway_schema_history WHERE version='1' AND success=1")" = 1
done
echo "[OK] CRUD 201/200/204/404, permisos 401/403, proxy frontend y seis historiales Flyway"
