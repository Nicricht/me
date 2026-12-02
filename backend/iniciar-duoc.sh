#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
# Only for a private, isolated local demonstration of this repository.
case "$(git remote get-url origin)" in
  https://github.com/Nicricht/me.git|https://github.com/Nicricht/me|git@github.com:Nicricht/me.git) ;;
  *)
  echo "Comprueba que este clon pertenece a Nicricht/me antes de iniciar." >&2
  exit 1;;
esac
if [[ -z "${EDUBIO_DEMO_PASSWORD:-}" ]]; then
  read -rsp "Clave local de demostracion (12-72 caracteres ASCII sin espacios): " EDUBIO_DEMO_PASSWORD
  echo
fi
export EDUBIO_DEMO_PASSWORD
trap 'unset EDUBIO_DEMO_PASSWORD' EXIT
[[ "$EDUBIO_DEMO_PASSWORD" =~ ^[[:graph:]]{12,72}$ ]] || { echo "Clave invalida"; exit 1; }
docker compose -f docker-compose.yml -f compose.duoc.yml up -d --build --wait --wait-timeout 480
docker compose ps
# Verify all three roles without displaying JWTs or credentials.
for pair in admin:ADMIN estudiante:STUDENT orientador:ORIENTADOR; do
  account="${pair%:*}@duoc.cl"; role="${pair#*:}"
  verified=false
  for attempt in $(seq 1 30); do
    if jq -nc --arg e "$account" --arg p "$EDUBIO_DEMO_PASSWORD" '{email:$e,password:$p}' |
       curl -fsS --connect-timeout 3 --max-time 10 -H 'Content-Type: application/json' --data-binary @- http://127.0.0.1:8080/api/auth/login 2>/dev/null |
       jq -e --arg r "$role" '.role == $r and (.token | type == "string")' >/dev/null; then
      verified=true; break
    fi
    sleep 2
  done
  if [[ "$verified" != true ]]; then
    echo "No se pudo verificar $account. Si ya existia, se conserva su clave y rol anteriores." >&2
    exit 1
  fi
  echo "[OK] $account ($role)"
done
for service in auth academic guidance notification analytics import; do
  curl -fsS --max-time 20 "http://127.0.0.1:8080/openapi/$service" |
    jq -e '.servers[0].url == "/" and .components.securitySchemes.bearerAuth.scheme == "bearer"' >/dev/null
done
curl -fsS --max-time 20 http://127.0.0.1:8088/api/ofertas | jq -e 'type == "array" and length > 0' >/dev/null
curl -fsS --max-time 20 http://127.0.0.1:8088/ >/dev/null
echo "[OK] Frontend HTTP, proxy, catalogo y seis contratos Swagger"
if [[ -n "${CODESPACE_NAME:-}" && -n "${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-}" ]]; then
  echo "Frontend: https://${CODESPACE_NAME}-8088.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
  echo "Swagger: https://${CODESPACE_NAME}-8080.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}/swagger-ui/index.html"
else
  echo "Frontend: http://localhost:8088"
  echo "Swagger: http://localhost:8080/swagger-ui/index.html"
fi
