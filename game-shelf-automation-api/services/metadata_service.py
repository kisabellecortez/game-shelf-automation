from repositories import metadata_repository

METADATA_TYPES = [
    "genres",
    "platforms",
    "themes",
    "game_modes",
    "player_perspectives",
    "keywords"
]

def sync_game_metadata(db, game_id: int, game_data: dict):
    for metadata_type in METADATA_TYPES:
        items = game_data.get(metadata_type) or []

        metadata_id_map = metadata_repository.upsert_metadata(
            db,
            metadata_type,
            items
        )

        metadata_repository.set_game_metadata(
            db,
            game_id,
            metadata_type,
            list(metadata_id_map.values())
        )


def get_game_metadata(db, game_id: int):
    metadata = {}

    for metadata_type in METADATA_TYPES:
        metadata[metadata_type] = metadata_repository.get_game_metadata(
            db,
            game_id,
            metadata_type
        )

    return metadata