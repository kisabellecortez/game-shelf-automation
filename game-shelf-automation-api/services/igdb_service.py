
import os
import time
import httpx
from dotenv import load_dotenv
from sqlalchemy.orm import Session
from repositories import igdb_repository
from services import metadata_service

load_dotenv()

IGDB_CLIENT_ID = os.getenv("IGDB_CLIENT_ID")
IGDB_CLIENT_SECRET = os.getenv("IGDB_CLIENT_SECRET")

IGDB_API_URL = "https://api.igdb.com/v4"
TWITCH_AUTH_URL = "https://id.twitch.tv/oauth2/token"

_access_token = None
_token_expiry = 0

def get_access_token():
    global _access_token, _token_expiry

    if not IGDB_CLIENT_ID or not IGDB_CLIENT_SECRET:
        raise ValueError("IGDB credentials are not configured.")

    if _access_token and time.time() < _token_expiry - 60:
        return _access_token

    response = httpx.post(
        TWITCH_AUTH_URL,
        params={
            "client_id": IGDB_CLIENT_ID,
            "client_secret": IGDB_CLIENT_SECRET,
            "grant_type": "client_credentials"
        },
        timeout=30
    )

    response.raise_for_status()

    token_data = response.json()

    _access_token = token_data["access_token"]
    _token_expiry = time.time() + token_data["expires_in"]

    return _access_token


def igdb_request(endpoint: str, query: str):
    access_token = get_access_token()

    response = httpx.post(
        f"{IGDB_API_URL}/{endpoint}",
        headers={
            "Client-ID": IGDB_CLIENT_ID,
            "Authorization": f"Bearer {access_token}",
            "Content-Type": "text/plain"
        },
        content=query,
        timeout=30
    )

    response.raise_for_status()

    return response.json()


def search_igdb_games(search_term: str, limit: int = 20):
    if not search_term or not search_term.strip():
        return []

    escaped_term = search_term.strip().replace("\\", "\\\\").replace('"', '\\"')

    query = f'''
        search "{escaped_term}";
        fields
            id,
            name,
            slug,
            cover.image_id,
            first_release_date,
            aggregated_rating,
            rating;
        limit {max(1, min(limit, 50))};
    '''

    return igdb_request("games", query)


def get_igdb_game(igdb_game_id: int):
    query = f'''
        fields
            id,
            name,
            slug,
            summary,
            storyline,
            cover.image_id,
            first_release_date,
            aggregated_rating,
            rating,
            game_type,
            franchise,
            url,
            genres.id,
            genres.name,
            platforms.id,
            platforms.name,
            platforms.abbreviation,
            themes.id,
            themes.name,
            game_modes.id,
            game_modes.name,
            player_perspectives.id,
            player_perspectives.name,
            keywords.id,
            keywords.name;
        where id = {int(igdb_game_id)};
        limit 1;
    '''

    results = igdb_request("games", query)

    return results[0] if results else None


def get_cached_game(db: Session, igdb_game_id: int):
    return igdb_repository.get_game_by_igdb_game_id(db, igdb_game_id)


def sync_igdb_game(db, igdb_id: int):
    try:
        game_data = get_igdb_game(igdb_id)

        if not game_data:
            return None

        game = igdb_repository.upsert_game(db, game_data)

        game_id = game["id"]

        metadata_service.sync_game_metadata(
            db,
            game_id,
            game_data
        )

        db.commit()

        return game_data

    except Exception:
        db.rollback()
        raise