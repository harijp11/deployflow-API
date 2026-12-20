
-- +goose Up

INSERT INTO roles (name, type, description, created_at, updated_at)
VALUES
    ('Super Admin', 'admin', 'Full platform access and control', NOW(), NOW()),
    ('User', 'user', 'Default role assigned to registered users', NOW(), NOW()),
    ('Developer', 'developer', 'Create and manage projects and deployments', NOW(), NOW()),
    ('Manager', 'manager', 'Manage teams and project activities', NOW(), NOW())
ON CONFLICT (name) DO NOTHING;


-- +goose Down

DELETE FROM roles
WHERE type IN ('admin', 'user', 'developer', 'manager')
AND NOT EXISTS (
    SELECT 1
    FROM user_roles
    WHERE user_roles.role_id = roles.id
);
