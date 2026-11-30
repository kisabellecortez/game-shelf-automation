from sqlalchemy import text
from sqlalchemy.orm import Session

METADATA_TABLES = {
    "genres": {
        "table": "genres",
        "junction": "game_genres",
        "foreign_key": "genre_id"
    },
    "platforms": {
        "table": "platforms",
        "junction": "game_platforms",
        "foreign_key": "platform_id"
    },
    "themes": {
        "table": "themes",
        "junction": "game_themes",
        "foreign_key": "theme_id"
    },
    "game_modes": {
        "table": "game_modes",
        "junction": "game_game_modes",
        "foreign_key": "game_mode_id"
    },
    "player_perspectives": {
        "table": "player_perspectives",
        "junction": "game_player_perspectives",
        "foreign_key": "perspective_id"
    },
    "keywords": {
        "table": "keywords",
        "junction": "game_keywords",
        "foreign_key": "keyword_id"
    }
}

def upsert_metadata(
    db: Session,
    metadata_type: str,
    items: list[dict]
):
    config = METADATA_TABLES.get(metadata_type)

    if not config:
        raise ValueError(f"Unsupported metadata type: {metadata_type}")

    table = config["table"]

    if metadata_type == "platforms":
        query = text(f"""
            INSERT INTO {table} (igdb_game_id, name, abbreviation)
            VALUES (:igdb_game_id, :name, :abbreviation)
            ON CONFLICT (igdb_game_id)
            DO UPDATE SET
                name = EXCLUDED.name,
                abbreviation = EXCLUDED.abbreviation
            RETURNING id, igdb_game_id
        """)
    else:
        query = text(f"""
            INSERT INTO {table} (igdb_game_id, name)
            VALUES (:igdb_game_id, :name)
            ON CONFLICT (igdb_game_id)
            DO UPDATE SET
                name = EXCLUDED.name
            RETURNING id, igdb_game_id
        """)

    db_ids = {}

    for item in items:
        params = {
            "igdb_game_id": item["id"],
            "name": item["name"]
        }

        if metadata_type == "platforms":
            params["abbreviation"] = item.get("abbreviation")

        result = db.execute(query, params).fetchone()

        db_ids[item["id"]] = result.id

    return db_ids


def get_metadata_ids(
    db: Session,
    metadata_type: str,
    igdb_game_ids: list[int]
):
    config = METADATA_TABLES.get(metadata_type)

    if not config:
        raise ValueError(f"Unsupported metadata type: {metadata_type}")

    table = config["table"]

    query = text(f"""
        SELECT id, igdb_game_id
        FROM {table}
        WHERE igdb_game_id = ANY(:igdb_game_ids)
    """)

    result = db.execute(query, {"igdb_game_ids": igdb_game_ids})

    return {
        row.igdb_game_id: row.id
        for row in result.fetchall()
    }


def set_game_metadata(
    db: Session,
    game_id: int,
    metadata_type: str,
    metadata_ids: list[int]
):
    config = METADATA_TABLES.get(metadata_type)

    if not config:
        raise ValueError(f"Unsupported metadata type: {metadata_type}")

    junction = config["junction"]
    foreign_key = config["foreign_key"]

    # Remove existing associations.
    db.execute(
        text(f"""
            DELETE FROM {junction}
            WHERE game_id = :game_id
        """),
        {"game_id": game_id}
    )

    # Insert the new associations.
    if metadata_ids:
        query = text(f"""
            INSERT INTO {junction} (game_id, {foreign_key})
            VALUES (:game_id, :metadata_id)
            ON CONFLICT DO NOTHING
        """)

        db.execute(
            query,
            [
                {
                    "game_id": game_id,
                    "metadata_id": metadata_id
                }
                for metadata_id in metadata_ids
            ]
        )


def get_game_metadata(
    db: Session,
    game_id: int,
    metadata_type: str
):
    config = METADATA_TABLES.get(metadata_type)

    if not config:
        raise ValueError(f"Unsupported metadata type: {metadata_type}")

    table = config["table"]
    junction = config["junction"]
    foreign_key = config["foreign_key"]

    query = text(f"""
        SELECT m.id, m.igdb_game_id, m.name
        FROM {junction} gm
        JOIN {table} m ON gm.{foreign_key} = m.id
        WHERE gm.game_id = :game_id
        ORDER BY m.name ASC
    """)

    result = db.execute(query, {"game_id": game_id})

    return [dict(row._mapping) for row in result.fetchall()]