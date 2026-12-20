
-- +goose Up

CREATE EXTENSION IF NOT EXISTS dblink;

INSERT INTO credentials (
    user_id,
    email,
    password_hash,
    password_changed_at,
    created_at,
    updated_at
)
SELECT
    remote_user.id,
    'admin@gmail.com',
    '$2y$10$XYvYNO4rdQL8rZvfwjwMPeOpRMzsQUQQtB1NCl2A892PZO303Vnzy',
    NOW(),
    NOW(),
    NOW()
FROM dblink(
    format(
        'host=%s port=%s dbname=%s user=%s password=%s',
         current_setting('app.db_host'),
         current_setting('app.db_port'),
         current_setting('app.user_db_name'),
         current_setting('app.db_user'),
         current_setting('app.db_password')
    ),
    'SELECT id FROM users WHERE email = ''admin@gmail.com'''
) AS remote_user(id BIGINT)
WHERE NOT EXISTS (
    SELECT 1
    FROM credentials
    WHERE email = 'admin@gmail.com'
);

INSERT INTO user_roles (
    user_id,
    role_id,
    created_at
)
SELECT
    credentials.user_id,
    roles.id,
    NOW()
FROM credentials
CROSS JOIN roles
WHERE credentials.email = 'admin@gmail.com'
  AND roles.name = 'Super Admin'
  AND roles.type = 'admin';


-- +goose Down

DELETE FROM user_roles
WHERE user_id = (
    SELECT user_id
    FROM credentials
    WHERE email = 'admin@gmail.com'
)
AND role_id = (
    SELECT id
    FROM roles
    WHERE name = 'Super Admin'
      AND type = 'admin'
);

DELETE FROM credentials
WHERE email = 'admin@gmail.com';
