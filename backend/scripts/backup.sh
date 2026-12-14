#!/usr/bin/env bash
set -euo pipefail

# Full server backup (PostgreSQL database + uploaded images) into a .tar.gz archive.
# Works with both the bundled `db` container and an external Postgres via DATABASE_URL.
#
# Usage:
#   ./scripts/backup.sh [output_dir]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$BACKEND_DIR"

if [[ -f .env ]]; then
  set -a
  # shellcheck disable=SC1091
  source .env
  set +a
fi

OUT_DIR="${1:-$BACKEND_DIR/backups}"
mkdir -p "$OUT_DIR"

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Backing up PostgreSQL database..."
if docker compose ps --status running --services 2>/dev/null | grep -qx "db"; then
  PG_USER="${POSTGRES_USER:-verger}"
  PG_DB="${POSTGRES_DB:-verger}"
  docker compose exec -T db pg_dump -U "$PG_USER" -d "$PG_DB" -Fc > "$TMP_DIR/db.dump"
else
  DB_URL="${DATABASE_URL:?DATABASE_URL must be set when bundled db container is not running}"
  if command -v pg_dump >/dev/null 2>&1; then
    pg_dump "$DB_URL" -Fc -f "$TMP_DIR/db.dump"
  else
    docker run --rm --network host postgres:16-alpine pg_dump "$DB_URL" -Fc > "$TMP_DIR/db.dump"
  fi
fi

echo "Backing up images..."
if docker compose ps --services 2>/dev/null | grep -qx "api"; then
  docker compose exec -T api tar -C /data/images -cf - . | gzip -c > "$TMP_DIR/images.tar.gz"
elif [[ -n "${IMAGES_DIR:-}" && -d "$IMAGES_DIR" ]]; then
  tar -C "$IMAGES_DIR" -czf "$TMP_DIR/images.tar.gz" .
else
  tar -czf "$TMP_DIR/images.tar.gz" --files-from /dev/null
fi

ARCHIVE="$OUT_DIR/verger-server-backup-$STAMP.tar.gz"
tar -C "$TMP_DIR" -czf "$ARCHIVE" db.dump images.tar.gz
echo "Backup created: $ARCHIVE"
