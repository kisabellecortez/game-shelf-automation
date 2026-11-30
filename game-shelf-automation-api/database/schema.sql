CREATE TYPE game_status AS ENUM (
    'Backlog',
    'Finished',
    'Abandoned',
    'Endless'
);

CREATE TABLE igdb_games (
    id SERIAL PRIMARY KEY,
    igdb_game_id BIGINT UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(255),
    summary TEXT,
    storyline TEXT,
    cover_image_id VARCHAR(255),
    genres TEXT[],
    platforms TEXT[],
    themes TEXT[],
    game_modes TEXT[],
    player_perspectives TEXT[],
    first_release_date DATE,
    igdb_rating NUMERIC(5, 2),
    aggregated_rating NUMERIC(5, 2),
    game_type_id BIGINT,
    igdb_url TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE games (
    id SERIAL PRIMARY KEY,
    igdb_game_id BIGINT UNIQUE NOT NULL,
    status game_status NOT NULL DEFAULT 'Backlog',
    rating NUMERIC(3, 1)
        CHECK (rating IS NULL OR rating BETWEEN 1 AND 10),
    platform_id VARCHAR(150),
    shelf_location_id INT,
    shelf_order_number INT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);