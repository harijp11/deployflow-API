-- +goose Up
-- +goose StatementBegin

ALTER TABLE users
ADD COLUMN status VARCHAR(20) NOT NULL DEFAULT 'active',
ADD CONSTRAINT chk_users_status
CHECK (status IN ('active', 'inactive', 'suspended'));

-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin

ALTER TABLE users
DROP CONSTRAINT chk_users_status,
DROP COLUMN status;

-- +goose StatementEnd