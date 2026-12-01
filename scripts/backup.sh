#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
mkdir -p backups

OUT="backups/db_$(date +%Y%m%d_%H%M%S).sql"

docker compose exec -T mariadb sh -c \
  'mariadb-dump -uroot -p"$(cat /run/secrets/db_root_password)" --all-databases' > "$OUT"

test -s "$OUT"

echo "Backup created successfully: $OUT"
ls -lh "$OUT"
