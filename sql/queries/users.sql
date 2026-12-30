-- name: CreateUser :one
INSERT INTO users (handle, display_name, email, password_hash)
VALUES ($1, $2, $3, $4)
RETURNING *;

-- name: GetUserByID :one
SELECT * FROM users
WHERE id = $1
LIMIT 1;

-- name: GetUserByEmail :one
SELECT * FROM users
WHERE email = $1
LIMIT 1;

-- name: GetUserByHandle :one
SELECT * FROM users
WHERE handle = $1
LIMIT 1;
