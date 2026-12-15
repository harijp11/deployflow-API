-- +goose Up
-- +goose StatementBegin

CREATE TABLE roles (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    type VARCHAR(50) NOT NULL,
    description VARCHAR(255) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_roles_type
        CHECK (type IN ('admin', 'user', 'manager', 'developer'))
);

-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin

DROP TABLE roles;

-- +goose StatementEnd