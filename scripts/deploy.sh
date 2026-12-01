#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

for f in .env secrets/db_root_password.txt secrets/db_password.txt \
         secrets/rabbitmq_credentials.conf secrets/application.properties \
         tomcat/application.war mariadb/init.sql; do
  [ -f "$f" ] || {
    echo "Missing required file: $f"
    exit 1
  }
done

docker compose up -d --build
docker compose ps
