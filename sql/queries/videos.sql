-- name: CreateVideo :one
INSERT INTO videos (
    id, user_id, title, description, visibility, raw_object_key, original_filename
) VALUES (
    $1, $2, $3, $4, $5, $6, $7
)
RETURNING *;

-- name: GetVideoByID :one
SELECT
    v.*,
    u.handle AS channel_handle,
    u.display_name AS channel_name,
    u.avatar_key AS channel_avatar_key,
    u.subscribers_count AS channel_subscribers_count
FROM videos v
JOIN users u ON u.id = v.user_id
WHERE v.id = $1
LIMIT 1;

-- name: MarkVideoProcessing :one
UPDATE videos
SET status = 'PROCESSING',
    file_size_bytes = $2,
    updated_at = NOW()
WHERE id = $1 AND status = 'UPLOADING'
RETURNING *;

-- name: MarkVideoReady :one
UPDATE videos
SET status = 'READY',
    hls_master_key = $2,
    thumbnail_key = $3,
    duration_sec = $4,
    max_resolution = $5,
    available_tiers = $6,
    published_at = COALESCE(published_at, NOW()),
    updated_at = NOW()
WHERE id = $1
RETURNING *;

-- name: MarkVideoFailed :one
UPDATE videos
SET status = 'FAILED',
    error_message = $2,
    updated_at = NOW()
WHERE id = $1
RETURNING *;

-- name: ListPublicVideos :many
SELECT
    v.id,
    v.title,
    v.thumbnail_key,
    v.duration_sec,
    v.views_count,
    v.published_at,
    u.id AS channel_id,
    u.handle AS channel_handle,
    u.display_name AS channel_name,
    u.avatar_key AS channel_avatar_key
FROM videos v
JOIN users u ON u.id = v.user_id
WHERE v.status = 'READY'
  AND v.visibility = 'PUBLIC'
ORDER BY v.published_at DESC, v.id DESC
LIMIT $1;
