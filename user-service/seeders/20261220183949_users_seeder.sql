-- +goose Up

INSERT INTO users (
    registration_id,
    first_name,
    last_name,
    email,
    status,
    created_at,
    updated_at
)
VALUES (
    'SUPER-ADMIN-001',
    'Admin',
    'Admin',
    'admin@gmail.com',
    'active',
    NOW(),
    NOW()
)
ON CONFLICT (email) DO NOTHING;


-- +goose Down

DELETE FROM users
WHERE email = 'admin@gmail.com'
AND registration_id = 'SUPER-ADMIN-001';