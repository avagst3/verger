# Verger Backend (`verger_back`)

Rust (`axum` + `sqlx` + PostgreSQL) backend for the **Verger** offline-first Flutter application.

## Features

- **Account management**: register, login (email or username), JWT access tokens + single-use rotating refresh tokens, Google Sign-In & Google account linking, profile update (`PATCH /account`), password change (`PUT /account/password`), account deletion (`DELETE /account`).
- **Offline-first sync**: `POST /sync/push` & `GET /sync/pull?cursor=...` across `fruits`, `orchards`, `lines`, `trees`, `comments`, and `notes` using monotonic `sync_seq` cursors, last-write-wins (`updatedAt`), permanent soft-deletion protection, and per-row savepoints so line-code conflicts never abort valid rows.
- **Image sync**: `POST /images/missing`, `PUT /images/:id`, `GET /images/:id`, `DELETE /images/:id` with magic-byte content sniffing (PNG, JPEG, GIF, WebP, BMP, HEIC, AVIF), size limits, per-user disk storage, and ownership isolation.
- **Data + image backup & restore**:
  - Per-user ZIP export (`GET /account/backup`) and restore (`POST /account/backup/restore`) containing `manifest.json`, `data.json`, and all `images/*`.
  - Server-wide `scripts/backup.sh` and `scripts/restore.sh` using `pg_dump` / `pg_restore` + image archive.
- **Docker ready**: run with either a bundled PostgreSQL container (`--profile db`) or an external PostgreSQL database (`DATABASE_URL`).

## Quickstart with Docker

1. Copy `.env.example` to `.env` and set a strong `JWT_SECRET`:

   ```sh
   cd backend
   cp .env.example .env
   ```

2. **Option A — Bundled PostgreSQL (Docker Compose):**

   ```sh
   docker compose --profile db up -d --build
   ```

3. **Option B — External PostgreSQL:**

   Edit `.env` and set `DATABASE_URL` to your external database, for example:

   ```env
   DATABASE_URL=postgres://verger:secret@db.example.com:5432/verger?sslmode=require
   ```

   Then start only the API container (no Postgres container will be created):

   ```sh
   docker compose up -d --build
   ```

4. Check health:

   ```sh
   curl http://localhost:8000/health
   # {"status":"ok"}
   ```

Database migrations in `migrations/` run automatically on startup.

## Running Locally Without Docker

```sh
cd backend
export DATABASE_URL=postgres://verger:verger@localhost:5432/verger
export JWT_SECRET=change-me-to-a-long-random-secret-key
cargo run --release
```

## API Endpoints

| Method | Path | Auth | Description |
| --- | --- | --- | --- |
| `GET` | `/health` | Public | Database connectivity check |
| `POST` | `/auth/register` | Public | Register with `{ id?, username, email, password }` |
| `POST` | `/auth/login` | Public | Login with `{ identifier, password }` |
| `POST` | `/auth/refresh` | Public | Rotate `{ refreshToken }` for a new token pair |
| `POST` | `/auth/logout` | Public | Revoke `{ refreshToken }` |
| `POST` | `/auth/google` | Public | Sign in / register via Google `{ idToken }` |
| `GET` | `/account` | Bearer | Current account details |
| `PATCH` | `/account` | Bearer | Update `username` and/or `email` |
| `PUT` | `/account/password` | Bearer | Change (or set) password |
| `POST` | `/account/google` | Bearer | Link a Google account `{ idToken }` |
| `DELETE` | `/account` | Bearer | Delete account, synced rows, and stored images |
| `GET` | `/account/backup` | Bearer | Download full ZIP backup (data + images) |
| `POST` | `/account/backup/restore` | Bearer | Restore user data + images from ZIP backup |
| `POST` | `/sync/push` | Bearer | Push pending local changes |
| `GET` | `/sync/pull?cursor=N` | Bearer | Pull server changes with `seq > N` |
| `POST` | `/images/missing` | Bearer | Check which UUID image ids are missing on server |
| `PUT` | `/images/:id` | Bearer | Upload image bytes (validated by magic bytes) |
| `GET` | `/images/:id` | Bearer | Download image bytes |
| `DELETE` | `/images/:id` | Bearer | Delete an image |

## Server Backups

Create a full PostgreSQL + images backup:

```sh
cd backend
./scripts/backup.sh
```

Restore from an archive:

```sh
cd backend
./scripts/restore.sh backups/verger-server-backup-YYYYMMDDTHHMMSSZ.tar.gz
```
