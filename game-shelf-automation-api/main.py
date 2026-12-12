from fastapi import FastAPI, Depends, HTTPException
from database_connection import get_db
from sqlalchemy import text, bindparam
from sqlalchemy.orm import Session
from ml_recommendation import feature_extraction
import joblib
from pathlib import Path
import pandas as pd
from fastapi.middleware.cors import CORSMiddleware
from ml_recommendation.knn_regressor import KNN_Regressor
import requests

app = FastAPI(
    title="Game Library API",
    version="1.0.0"
)

origins = [
    "http://localhost:3000",
    "http://127.0.0.1:3000",
    "http://172.19.0.1:3000"
]

app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"]
)

@app.get("/")
def root():
    return {"message": "Game Library API is running."}


"""
    Retrieve id, name, and cover image for all games played by the user. 
"""
@app.get("/games", tags=["Games"])
def get_all_games(db: Session = Depends(get_db)):
    query = text("""
        SELECT 
            g.id,
            g.igdb_game_id,
            igdb.name,
            igdb.cover_image_id
        FROM games g
        INNER JOIN igdb_games igdb
            ON g.igdb_game_id = igdb.igdb_game_id;
    """)

    return db.execute(query).mappings().all()


"""
    Retrieve id, name, and cover image for game on shelf. 
    Used in the shelf page. 
"""
@app.get("/games/shelf", tags=["Games"])
def get_shelf_games(db: Session = Depends(get_db)):
    query = text("""
        SELECT 
            g.id,
            g.igdb_game_id,
            igdb.name,
            igdb.cover_image_id
        FROM games g
        INNER JOIN igdb_games igdb
            ON g.igdb_game_id = igdb.igdb_game_id
        WHERE g.shelf_location_id IS NOT NULL
        AND g.shelf_order_number IS NOT NULL;
    """)

    return db.execute(query).mappings().all()


"""
    Get top 3 recommended games. 
"""
@app.get("/games/recommendations", tags=["Games"])
def get_recommended_games(db: Session = Depends(get_db)):
    model_path = (
        Path(__file__).resolve().parent
        / "ml_recommendation"
        / "knn_model.joblib"
    )

    saved_data = joblib.load(model_path)

    model = saved_data["model"]
    encoders = saved_data["encoders"]

    candidate_games = get_candidate_games(db)

    if not candidate_games:
        raise HTTPException(
            status_code=404,
            detail="No candidate games found"
        )

    candidate_game_vectors = (
        feature_extraction.transform_candidate_games(
            candidate_games,
            encoders
        )
    )

    predicted_ratings = model.predict(candidate_game_vectors)

    for game, rating in zip(candidate_games, predicted_ratings):
        game["predicted_rating"] = float(rating)

    recommendations = sorted(
        candidate_games,
        key=lambda game: game["predicted_rating"],
        reverse=True
    )[:3]

    recommendations_igdb_ids = [
        game["igdb_game_id"]
        for game in recommendations
    ]

    query = text("""
        SELECT
            igdb_game_id,
            name,
            summary,
            storyline,
            cover_image_id,
            genres,
            platforms,
            themes,
            game_modes,
            first_release_date,
            igdb_rating,
            aggregated_rating,
            game_type_id
        FROM igdb_games
        WHERE igdb_game_id IN :recommendations_igdb_ids
    """).bindparams(
        bindparam(
            "recommendations_igdb_ids",
            expanding=True
        )
    )

    result = db.execute(
        query,
        {
            "recommendations_igdb_ids": recommendations_igdb_ids
        }
    )

    recommended_games = [
        dict(game)
        for game in result.mappings().all()
    ]

    recommendation_order = {
        game["igdb_game_id"]: index
        for index, game in enumerate(recommendations)
    }

    recommended_games.sort(
        key=lambda game: recommendation_order.get(
            game["igdb_game_id"],
            float("inf")
        )
    )

    predicted_rating_lookup = {
        game["igdb_game_id"]: game["predicted_rating"]
        for game in recommendations
    }

    for game in recommended_games:
        game["predicted_rating"] = predicted_rating_lookup.get(
            game["igdb_game_id"]
        )

    return recommended_games


"""
    Retrieve game by id.
    Used in game.tsx.
"""
@app.get("/games/{id}", tags=["Games"])
def get_game_by_id(id: int, db: Session = Depends(get_db)):
    query = text("""
        SELECT 
            g.id,
            igdb.igdb_game_id,
            g.status,
            g.rating,
            g.platform,
            g.shelf_location_id,
            g.shelf_order_number,
            igdb.name,
            igdb.summary,
            igdb.storyline,
            igdb.cover_image_id,
            igdb.genres,
            igdb.themes
        FROM games g
        INNER JOIN igdb_games igdb
            ON g.igdb_game_id = igdb.igdb_game_id
        WHERE igdb.igdb_game_id = :id;
    """)

    result = db.execute(query, {"id": id})

    game = result.mappings().first()

    if game is None:
        raise HTTPException(
            status_code=404,
            detail="Game not found"
        )

    return game


"""
    Send request to microcontroller to retrieve game from shelf. 
"""
@app.post("/games/{id}/retrieve", tags=["Games"])
def retrieve_game(id: int, db: Session = Depends(get_db)):
    query = text("""
        SELECT
            shelf_location_id,
            shelf_order_number
        FROM games
        WHERE id = :id;
    """)

    result = db.execute(query, {"id": id})

    game = result.mappings().first()

    if game is None:
        raise HTTPException(
            status=404, 
            detail="Game not found"
        )

    url = "http://192.168.2.102/retrieve"
    payload = {
        "game_position": game["shelf_order_number"]
    }
    headers = {
        "Accept": "application/json"
    }

    try:
        response = requests.post(
            url, 
            json=payload,
            headers=headers,
            timeout=60
        )

        response.raise_for_status()
        data = response.json()

    except requests.RequestException as e:
        raise HTTPException(
            status_code=503,
            detail=f"ESP32 communication failed."
        )

    return {
        "success": True,
        "essage": data,
        "game_id": id,
        "game_position": game["shelf_order_number"]
    }


"""
    Retrieve IGDB game by id. 
"""
@app.get("/games/igdb/{id}", tags=["Games"])
def get_igdb_game_by_id(id: int, db: Session = Depends(get_db)):
    query = text("""
        SELECT
            igdb_game_id,
            name,
            summary,
            storyline,
            cover_image_id,
            genres,
            platforms,
            themes,
            game_modes,
            first_release_date,
            igdb_rating,
            aggregated_rating,
            game_type_id
        FROM igdb_games
        WHERE igdb_game_id = :id;
    """)

    result = db.execute(query, {"id": id})

    game = result.mappings().first()

    if game is None:
        raise HTTPException(
            status_code=404,
            detail="Game not found"
        )

    return game


"""
    Retrieve games from igdb_games table that don't have matching rows in games table.
    These games are used as candidates for the recommendation system. 
"""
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

    candidate_games = db.execute(query).mappings().all()

    return [dict(game) for game in candidate_games]
