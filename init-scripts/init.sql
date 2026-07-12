-- This script runs automatically on first Postgres container startup
-- (mounted into /docker-entrypoint-initdb.d via docker-compose)

CREATE TABLE IF NOT EXISTS item (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT
);

INSERT INTO item (name, description)
VALUES
    ('Sample Item 1', 'Created automatically on first run'),
    ('Sample Item 2', 'Demonstrates Docker volume + init scripts')
ON CONFLICT DO NOTHING;
