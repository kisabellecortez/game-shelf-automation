from sqlalchemy import text
from sqlalchemy.orm import Session

def get_all_games(db: Session):
    query = text("""
        SELECT
            g.id,
            g.shelf_location_id,
            g.shelf_order_number,
            ig.igdb_game_id,
            ig.name,
            ig.slug,
            ig.summary,
            ig.cover_image_id,
            ig.first_release_date,
            ig.igdb_rating,
            g.status,
            g.rating AS personal_rating,
            p.name AS platform
        FROM games g
        JOIN igdb_games ig
            ON g.game_id = ig.id
        JOIN platforms p
            ON g.platform_id = p.id
        ORDER BY ig.name ASC;
    """)

    result = db.execute(query)

    return [
        dict(row._mapping)
        for row in result.fetchall()
    ]


def get_shelf_games(db: Session):
    query = text("""
        SELECT
            g.id,
            g.shelf_location_id,
            g.shelf_order_number,
            ig.igdb_game_id,
            ig.name,
            ig.slug,
            ig.summary,
            ig.cover_image_id,
            ig.first_release_date,
            ig.igdb_rating,
            g.status,
            g.rating AS personal_rating,
            p.name AS platform
        FROM games g
        JOIN igdb_games ig
            ON g.game_id = ig.id
        JOIN platforms p
            ON g.platform_id = p.id
        WHERE g.shelf_location_id IS NOT NULL
        AND g.shelf_order_number IS NOT NULL
        ORDER BY ig.name ASC;
    """)

    result = db.execute(query)

    return [
        dict(row._mapping)
        for row in result.fetchall()
    ]


def get_game_by_id(db: Session, game_id: int):
    query = text("""
        SELECT
            g.id,
            g.shelf_location_id,
            g.shelf_order_number,
            ig.igdb_game_id,
            ig.name,
            ig.slug,
            ig.summary,
            ig.cover_image_id,
            ig.first_release_date,
            ig.igdb_rating,
            g.status,
            g.rating AS personal_rating,
            p.name AS platform
        FROM games g
        JOIN igdb_games ig
            ON g.game_id = ig.id
        JOIN platforms p
            ON g.platform_id = p.id
        WHERE g.id = :game_id
        ORDER BY ig.name ASC;
    """)

    result = db.execute(
        query,
        {"game_id": game_id}
    )

    row = result.fetchone()

    return dict(row._mapping) if row else None


def get_games_by_status(db: Session, status: str):
    query = text("""
        SELECT
            g.id,
            g.shelf_location_id,
            g.shelf_order_number,
            ig.igdb_game_id,
            ig.name,
            ig.slug,
            ig.summary,
            ig.cover_image_id,
            ig.first_release_date,
            ig.igdb_rating,
            g.status,
            g.rating AS personal_rating,
            p.name AS platform
        FROM games g
        JOIN igdb_games ig
            ON g.game_id = ig.id
        JOIN platforms p
            ON g.platform_id = p.id
        WHERE g.status = :status
        ORDER BY ig.name ASC;
    """)

    result = db.execute(
        query,
        {"status": status}
    )

    return [
        dict(row._mapping)
        for row in result.fetchall()
    ]