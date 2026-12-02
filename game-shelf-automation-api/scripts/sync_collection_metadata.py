from sqlalchemy import text
from database_connection import SessionLocal
from services import igdb_service

def sync_collection_metadata():
    db = SessionLocal()

    try:
        result = db.execute(text("""
            SELECT DISTINCT igdb_game_id
            FROM games
            WHERE igdb_game_id IS NOT NULL
            ORDER BY igdb_game_id
        """))

        igdb_ids = result.scalars().all()

        print(f"Found {len(igdb_ids)} games to synchronize.")

        successful = 0
        failed = 0

        for index, igdb_id in enumerate(igdb_ids, start=1):
            try:
                print(
                    f"\n[{index}/{len(igdb_ids)}] "
                    f"Synchronizing IGDB ID: {igdb_id}"
                )

                game = igdb_service.sync_igdb_game(
                    db,
                    igdb_id
                )

                if game:
                    successful += 1
                    print(
                        f"Successfully synchronized: "
                        f"{game.get('name', igdb_id)}"
                    )
                else:
                    failed += 1
                    print(f"Game {igdb_id} was not found on IGDB.")

            except Exception as error:
                db.rollback()
                failed += 1

                print(f"Failed to synchronize {igdb_id}: {error}")

        print("\n" + "=" * 45)
        print("Synchronization complete.")
        print(f"Total games: {len(igdb_ids)}")
        print(f"Successful: {successful}")
        print(f"Failed: {failed}")
        print("=" * 45)

        igdb_service.get_new_igdb_games(db)

    finally:
        db.close()


if __name__ == "__main__":
    sync_collection_metadata()