import pandas as pd
import numpy as np
from sklearn.preprocessing import MultiLabelBinarizer
from sqlalchemy import text
from sqlalchemy.orm import Session

FEATURE_CONFIG = {
    "genres": 3.0,
    "themes": 3.0,
    "platforms": 2.5,
    "game_modes": 1.0,
    "player_perspectives": 0.5
}

def get_feature_vectors(db: Session):
    query = text("""
        SELECT
            igdb_game_id,
            genres,
            themes,
            platforms,
            game_modes,
            player_perspectives
        FROM igdb_games;
    """)

    result = db.execute(query)
    df = pd.DataFrame(result.mappings().all())

    if df.empty:
        return pd.DataFrame(), np.empty((0, 0)), {}, np.array([])

    feature_dfs = []
    weighted_features = []
    encoders = {}

    for category, weight in FEATURE_CONFIG.items():

        metadata = df[category].apply(
            lambda values: values if isinstance(values, (list, tuple, set)) else []
        )

        mlb = MultiLabelBinarizer()
        features = mlb.fit_transform(metadata)

        feature_df = pd.DataFrame(
            features,
            columns=[f"{category}_{x}" for x in mlb.classes_],
            index=df["igdb_game_id"]
        )

        feature_dfs.append(feature_df)
        weighted_features.append(features * np.sqrt(weight))

        encoders[category] = mlb

    feature_matrix = pd.concat(feature_dfs, axis=1)
    weighted_feature_matrix = np.hstack(weighted_features)

    game_ids = df["igdb_game_id"].to_numpy()

    return feature_matrix, weighted_feature_matrix, encoders, game_ids


def transform_candidate_games(candidate_games, encoders):
    weighted_features = []

    for category, weight in FEATURE_CONFIG.items():

        metadata = [
            [
                item["name"]
                for item in (game.get(category) or [])
                if item.get("name")
            ]
            for game in candidate_games
        ]

        mlb = encoders[category]
        features = mlb.transform(metadata)

        weighted_features.append(
            features * np.sqrt(weight)
        )

    return np.hstack(weighted_features)
