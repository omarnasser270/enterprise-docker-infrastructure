#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "===== CONTAINER STATUS ====="
docker compose ps

echo "===== NON-ROOT USERS ====="
for s in nginx tomcat mariadb memcached rabbitmq; do
  printf '%s: ' "$s"
  docker compose exec -T "$s" id
done

echo "===== HTTP HEALTH ====="
curl -fsS -o /dev/null -w "nginx /health: %{http_code}\n" http://localhost/health
curl -fsS -o /dev/null -w "application /: %{http_code}\n" http://localhost/

echo "===== PUBLISHED PORTS ====="
docker compose ps --format '{{.Service}}: {{.Ports}}'

echo "===== VALIDATION COMPLETE ====="
