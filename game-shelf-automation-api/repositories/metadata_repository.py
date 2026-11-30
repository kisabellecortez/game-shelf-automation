
from sqlalchemy import text
from sqlalchemy.orm import Session


METADATA_COLUMNS = {
    "genres",
    "platforms",
    "themes",
    "game_modes",
    "player_perspectives"
}


def set_game_metadata(
    db: Session,
    igdb_game_id: int,
    metadata_type: str,
    metadata_names: list[str]
):
    if metadata_type not in METADATA_COLUMNS:
        raise ValueError(f"Unsupported metadata type: {metadata_type}")

    query = text(f"""
        UPDATE igdb_games
        SET {metadata_type} = :metadata_names,
            updated_at = NOW()
        WHERE igdb_game_id = :igdb_game_id
    """)

    db.execute(
        query,
        {
            "igdb_game_id": igdb_game_id,
            "metadata_names": metadata_names
        }
    )


def get_game_metadata(
    db: Session,
    igdb_game_id: int,
    metadata_type: str
):
    if metadata_type not in METADATA_COLUMNS:
        raise ValueError(f"Unsupported metadata type: {metadata_type}")

    query = text(f"""
        SELECT {metadata_type}
        FROM igdb_games
        WHERE igdb_game_id = :igdb_game_id
    """)

    result = db.execute(
        query,
        {"igdb_game_id": igdb_game_id}
    ).fetchone()

    if not result:
        return []

    return result[0] or []


def get_all_game_metadata(
    db: Session,
    igdb_game_id: int
):
    query = text("""
        SELECT
            genres,
            platforms,
            themes,
            game_modes,
            player_perspectives
        FROM igdb_games
        WHERE igdb_game_id = :igdb_game_id
    """)

    result = db.execute(
        query,
        {"igdb_game_id": igdb_game_id}
    ).mappings().first()

    if not result:
        return {}

    return {
        metadata_type: result[metadata_type] or []
        for metadata_type in METADATA_COLUMNS
    }
