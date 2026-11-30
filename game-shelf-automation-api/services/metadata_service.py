from repositories import metadata_repository

METADATA_TYPES = [
    "genres",
    "platforms",
    "themes",
    "game_modes",
    "player_perspectives"
]

def sync_game_metadata(db, igdb_game_id: int, game_data: dict):
    for metadata_type in METADATA_TYPES:
        metadata_names = [
            item["name"]
            for item in (game_data.get(metadata_type) or [])
            if item.get("name")
        ]

        metadata_repository.set_game_metadata(
            db,
            igdb_game_id,
            metadata_type,
            metadata_names
        )


def get_game_metadata(db, igdb_game_id: int):
    return metadata_repository.get_all_game_metadata(
        db,
        igdb_game_id
    )