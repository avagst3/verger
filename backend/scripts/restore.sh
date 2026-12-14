#!/usr/bin/env bash
set -euo pipefail

# Restores a full server backup created by scripts/backup.sh.
#
# Usage:
#   ./scripts/restore.sh <path/to/verger-server-backup-*.tar.gz>

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <backup-archive.tar.gz>" >&2
  exit 1
fi

ARCHIVE="$(realpath "$1")"
if [[ ! -f "$ARCHIVE" ]]; then
  echo "Archive not found: $ARCHIVE" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$BACKEND_DIR"

if [[ -f .env ]]; then
  set -a
  # shellcheck disable=SC1091
  source .env
  set +a
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
tar -C "$TMP_DIR" -xzf "$ARCHIVE"

echo "Restoring PostgreSQL database..."
if docker compose ps --status running --services 2>/dev/null | grep -qx "db"; then
  PG_USER="${POSTGRES_USER:-verger}"
  PG_DB="${POSTGRES_DB:-verger}"
  docker compose exec -T db pg_restore -U "$PG_USER" -d "$PG_DB" --clean --if-exists --no-owner < "$TMP_DIR/db.dump"
else
  DB_URL="${DATABASE_URL:?DATABASE_URL must be set when bundled db container is not running}"
  if command -v pg_restore >/dev/null 2>&1; then
    pg_restore -d "$DB_URL" --clean --if-exists --no-owner "$TMP_DIR/db.dump"
  else
    docker run --rm -i --network host postgres:16-alpine pg_restore -d "$DB_URL" --clean --if-exists --no-owner < "$TMP_DIR/db.dump"
  fi
fi

echo "Restoring images..."
if docker compose ps --status running --services 2>/dev/null | grep -qx "api"; then
  docker compose exec -T api sh -c 'rm -rf /data/images/* && tar -C /data/images -xzf -' < "$TMP_DIR/images.tar.gz"
elif [[ -n "${IMAGES_DIR:-}" ]]; then
  mkdir -p "$IMAGES_DIR"
  rm -rf "${IMAGES_DIR:?}"/*
  tar -C "$IMAGES_DIR" -xzf "$TMP_DIR/images.tar.gz"
fi

echo "Restore complete."
