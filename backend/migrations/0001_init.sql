-- Global monotonic sequence used as the sync pull cursor.
CREATE SEQUENCE IF NOT EXISTS sync_seq START 1;

-- Accounts
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY,
    username TEXT NOT NULL,
    email TEXT NOT NULL,
    password_hash TEXT,
    google_sub TEXT UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS users_email_lower_key ON users (LOWER(email));
CREATE UNIQUE INDEX IF NOT EXISTS users_username_lower_key ON users (LOWER(username));

-- Single-use rotating refresh tokens (stored as SHA-256 hex)
CREATE TABLE IF NOT EXISTS refresh_tokens (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash TEXT NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS refresh_tokens_user_id_idx ON refresh_tokens (user_id);

-- Synced domain tables (parent-first dependency order)
CREATE TABLE IF NOT EXISTS fruits (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    type TEXT,
    flowering_from INT,
    flowering_to INT,
    harvest_from INT,
    harvest_to INT,
    description TEXT,
    illustration_image_id UUID,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    deleted_at TIMESTAMPTZ,
    seq BIGINT NOT NULL
);

CREATE INDEX IF NOT EXISTS fruits_user_seq_idx ON fruits (user_id, seq);

CREATE TABLE IF NOT EXISTS orchards (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    place TEXT NOT NULL,
    description TEXT,
    illustration_image_id UUID,
    map_image_id UUID,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    deleted_at TIMESTAMPTZ,
    seq BIGINT NOT NULL
);

CREATE INDEX IF NOT EXISTS orchards_user_seq_idx ON orchards (user_id, seq);

CREATE TABLE IF NOT EXISTS lines (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    orchard_id UUID NOT NULL REFERENCES orchards(id) ON DELETE CASCADE,
    code TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    deleted_at TIMESTAMPTZ,
    seq BIGINT NOT NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS lines_orchard_id_code_key
    ON lines (orchard_id, code)
    WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS lines_user_seq_idx ON lines (user_id, seq);

CREATE TABLE IF NOT EXISTS trees (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    line_id UUID NOT NULL REFERENCES lines(id) ON DELETE CASCADE,
    fruit_id UUID REFERENCES fruits(id) ON DELETE SET NULL,
    name TEXT NOT NULL,
    description TEXT,
    planted_at TIMESTAMPTZ,
    position INT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    deleted_at TIMESTAMPTZ,
    seq BIGINT NOT NULL
);

CREATE INDEX IF NOT EXISTS trees_user_seq_idx ON trees (user_id, seq);

CREATE TABLE IF NOT EXISTS comments (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    tree_id UUID NOT NULL REFERENCES trees(id) ON DELETE CASCADE,
    date TIMESTAMPTZ NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    deleted_at TIMESTAMPTZ,
    seq BIGINT NOT NULL
);

CREATE INDEX IF NOT EXISTS comments_user_seq_idx ON comments (user_id, seq);

CREATE TABLE IF NOT EXISTS notes (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    date TIMESTAMPTZ NOT NULL,
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    body TEXT,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    deleted_at TIMESTAMPTZ,
    seq BIGINT NOT NULL
);

CREATE INDEX IF NOT EXISTS notes_user_seq_idx ON notes (user_id, seq);

-- Uploaded binary images metadata (files stored on disk under IMAGES_DIR)
CREATE TABLE IF NOT EXISTS images (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    content_type TEXT NOT NULL,
    size_bytes BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS images_user_id_idx ON images (user_id);
