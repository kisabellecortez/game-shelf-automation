from sqlalchemy import text
from sqlalchemy.orm import Session
from datetime import datetime, timezone
import pandas as pd 

def get_candidate_games(db: Session):
    query = text("""
        SELECT
            ig.igdb_game_id,
            ig.genres,
            ig.themes,
            ig.platforms,
            ig.game_modes,
            ig.player_perspectives
        FROM igdb_games ig
        WHERE NOT EXISTS (
            SELECT 1
            FROM games g
            WHERE g.igdb_game_id = ig.igdb_game_id
        );
    """)

    return db.execute(query).mappings().all()


def get_game_by_igdb_game_id(db: Session, igdb_game_id: int):
    query = text("""
        SELECT * FROM igdb_games
        WHERE igdb_game_id = :igdb_game_id
    """)

    result = db.execute(query, {"igdb_game_id": igdb_game_id}).fetchone()

    return dict(result._mapping) if result else None


def get_game_by_id(db: Session, game_id: int):
    query = text("""
        SELECT * FROM igdb_games
        WHERE id = :game_id
    """)

    result = db.execute(query, {"game_id": game_id}).fetchone()

    return dict(result._mapping) if result else None


def search_games(db: Session, search_term: str, limit: int = 20):
    query = text("""
        SELECT id, igdb_game_id, name, cover_image_id, first_release_date,
               aggregated_rating
        FROM igdb_games
        WHERE name ILIKE :search_term
        ORDER BY name ASC
        LIMIT :limit
    """)

    result = db.execute(
        query,
        {
            "search_term": f"%{search_term}%",
            "limit": limit
        }
    )

    return [dict(row._mapping) for row in result.fetchall()]


def get_games_by_ids(db: Session, game_ids: list[int]):
    query = text("""
        SELECT * FROM igdb_games
        WHERE id = ANY(:game_ids)
    """)

    result = db.execute(query, {"game_ids": game_ids})

    return [dict(row._mapping) for row in result.fetchall()]


def upsert_game(db, game: dict):
    query = text("""
        INSERT INTO igdb_games (
            igdb_game_id,
            name,
            slug,
            summary,
            storyline,
            cover_image_id,
            first_release_date,
            igdb_rating,
            aggregated_rating,
            game_type_id,
            igdb_url
        )
        VALUES (
            :igdb_game_id,
            :name,
            :slug,
            :summary,
            :storyline,
            :cover_image_id,
            :first_release_date,
            :igdb_rating,
            :aggregated_rating,
            :game_type_id,
            :igdb_url
        )
        ON CONFLICT (igdb_game_id)
        DO UPDATE SET
            name = EXCLUDED.name,
            slug = EXCLUDED.slug,
            summary = EXCLUDED.summary,
            storyline = EXCLUDED.storyline,
            cover_image_id = EXCLUDED.cover_image_id,
            first_release_date = EXCLUDED.first_release_date,
            igdb_rating = EXCLUDED.igdb_rating,
            aggregated_rating = EXCLUDED.aggregated_rating,
            game_type_id = EXCLUDED.game_type_id,
            igdb_url = EXCLUDED.igdb_url,
            updated_at = CURRENT_TIMESTAMP
        RETURNING id;
    """)

    first_release_date = game.get("first_release_date")

    if first_release_date is not None:
        first_release_date = datetime.fromtimestamp(
            first_release_date,
            tz=timezone.utc
        ).date()

    params = {
        "igdb_game_id": game["id"],
        "name": game.get("name"),
        "slug": game.get("slug"),
        "summary": game.get("summary"),
        "storyline": game.get("storyline"),

        "cover_image_id": (
            game.get("cover", {}).get("image_id")
            if game.get("cover")
            else None
        ),

        "first_release_date": first_release_date,

        "igdb_rating": game.get("rating"),
        "aggregated_rating": game.get("aggregated_rating"),

        "game_type_id": game.get("game_type"),
        "igdb_url": game.get("url")
    }

    result = db.execute(query, params)

    return {"id": result.scalar_one()}