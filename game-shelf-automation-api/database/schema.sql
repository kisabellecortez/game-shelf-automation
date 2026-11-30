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
    first_release_date DATE,
    igdb_rating NUMERIC(5, 2),
    igdb_rating_count INT,
    aggregated_rating NUMERIC(5, 2),
    total_rating NUMERIC(5, 2),
    game_type_id BIGINT,
    franchise_id BIGINT,
    igdb_url TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE genres (
    id SERIAL PRIMARY KEY,
    igdb_game_id BIGINT UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE platforms (
    id SERIAL PRIMARY KEY,
    igdb_game_id BIGINT UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    abbreviation VARCHAR(50)
);

CREATE TABLE themes (
    id SERIAL PRIMARY KEY,
    igdb_game_id BIGINT UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE game_modes (
    id SERIAL PRIMARY KEY,
    igdb_game_id BIGINT UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE player_perspectives (
    id SERIAL PRIMARY KEY,
    igdb_game_id BIGINT UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE keywords (
    id SERIAL PRIMARY KEY,
    igdb_game_id BIGINT UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL
);

CREATE TABLE game_genres (
    game_id INT REFERENCES igdb_games(id),
    genre_id INT REFERENCES genres(id),
    PRIMARY KEY (game_id, genre_id)
);

CREATE TABLE game_platforms (
    game_id INT REFERENCES igdb_games(id),
    platform_id INT REFERENCES platforms(id),
    PRIMARY KEY (game_id, platform_id)
);

CREATE TABLE game_themes (
    game_id INT REFERENCES igdb_games(id),
    theme_id INT REFERENCES themes(id),
    PRIMARY KEY (game_id, theme_id)
);

CREATE TABLE game_game_modes (
    game_id INT REFERENCES igdb_games(id),
    game_mode_id INT REFERENCES game_modes(id),
    PRIMARY KEY (game_id, game_mode_id)
);

CREATE TABLE game_player_perspectives (
    game_id INT REFERENCES igdb_games(id),
    perspective_id INT REFERENCES player_perspectives(id),
    PRIMARY KEY (game_id, perspective_id)
);

CREATE TABLE game_keywords (
    game_id INT REFERENCES igdb_games(id),
    keyword_id INT REFERENCES keywords(id),
    PRIMARY KEY (game_id, keyword_id)
);

CREATE TABLE games (
    id SERIAL PRIMARY KEY,
    igdb_game_id BIGINT UNIQUE NOT NULL,
    status game_status NOT NULL DEFAULT 'Backlog',
    rating NUMERIC(3, 1)
        CHECK (rating IS NULL OR rating BETWEEN 1 AND 10),
    platform_id INT REFERENCES platforms(id),
    shelf_location_id INT,
    shelf_order_number INT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);