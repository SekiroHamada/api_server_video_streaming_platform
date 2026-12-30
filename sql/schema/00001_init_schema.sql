-- +goose Up
CREATE TABLE users (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    handle            VARCHAR(30) UNIQUE NOT NULL,
    display_name      VARCHAR(80) NOT NULL,
    email             VARCHAR(255) UNIQUE NOT NULL,
    password_hash     TEXT NOT NULL,
    bio               TEXT NOT NULL DEFAULT '',
    avatar_key        TEXT,
    banner_key        TEXT,
    subscribers_count BIGINT NOT NULL DEFAULT 0,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE videos (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id           UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title             VARCHAR(150) NOT NULL,
    description       TEXT NOT NULL DEFAULT '',
    status            TEXT NOT NULL DEFAULT 'UPLOADING'
                      CHECK (status IN ('UPLOADING', 'PROCESSING', 'READY', 'FAILED')),
    visibility        TEXT NOT NULL DEFAULT 'PUBLIC'
                      CHECK (visibility IN ('PUBLIC', 'UNLISTED', 'PRIVATE')),
    raw_object_key    TEXT NOT NULL,
    hls_master_key    TEXT,
    thumbnail_key     TEXT,
    original_filename TEXT NOT NULL,
    file_size_bytes   BIGINT NOT NULL DEFAULT 0,
    duration_sec      DOUBLE PRECISION,
    max_resolution    VARCHAR(16),
    available_tiers   JSONB NOT NULL DEFAULT '[]'::jsonb,
    error_message     TEXT,
    views_count       BIGINT NOT NULL DEFAULT 0,
    likes_count       BIGINT NOT NULL DEFAULT 0,
    dislikes_count    BIGINT NOT NULL DEFAULT 0,
    comments_count    BIGINT NOT NULL DEFAULT 0,
    published_at      TIMESTAMPTZ,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE refresh_tokens (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id    UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash TEXT UNIQUE NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,
    revoked_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_videos_public_feed
    ON videos (published_at DESC, id DESC)
    WHERE status = 'READY' AND visibility = 'PUBLIC';

CREATE INDEX idx_videos_user
    ON videos (user_id, created_at DESC);

CREATE INDEX idx_refresh_tokens_user
    ON refresh_tokens (user_id);

-- +goose Down
DROP TABLE IF EXISTS refresh_tokens;
DROP TABLE IF EXISTS videos;
DROP TABLE IF EXISTS users;
