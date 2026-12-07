import numpy as np
import pandas as pd
import numpy as np
from sqlalchemy import text
from sqlalchemy.orm import Session
from sklearn.model_selection import train_test_split
from ml_recommendation.feature_extraction import get_feature_vectors
from database_connection import SessionLocal
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score
import joblib
from pathlib import Path
from ml_recommendation.knn_regressor import KNN_Regressor

def train_and_save_model(db: Session):
    model, encoders = main(db)

    model_path = Path(__file__).resolve().parent / "knn_model.joblib"

    joblib.dump({
        "model": model,
        "encoders": encoders
    }, model_path)

    print(f"\nModel saved to: {model_path}")


def main(db: Session):
    feature_matrix, weighted_features, encoders, game_ids = (
        get_feature_vectors(db)
    )

    query = text("""
        SELECT igdb_game_id, rating
        FROM games
        WHERE rating IS NOT NULL;
    """)

    result = db.execute(query)
    ratings_df = pd.DataFrame(result.mappings().all())

    id_to_index = {
        game_id: i for i, game_id in enumerate(game_ids)
    }

    rated_games = ratings_df[
        ratings_df["igdb_game_id"].isin(id_to_index)
    ].drop_duplicates(subset=["igdb_game_id"])

    train_indices = [
        id_to_index[game_id]
        for game_id in rated_games["igdb_game_id"]
    ]

    X = weighted_features[train_indices]
    y = rated_games["rating"].to_numpy(dtype=float)

    x_train, x_test, y_train, y_test = train_test_split(
        X,
        y,
        test_size=1/3,
        random_state=0
    )

    evaluation_model = KNN_Regressor(4)
    evaluation_model.fit(x_train, y_train)

    y_pred = evaluation_model.predict(x_test)

    mae = mean_absolute_error(y_test, y_pred)
    mse = mean_squared_error(y_test, y_pred)
    rmse = np.sqrt(mse)
    r2 = r2_score(y_test, y_pred)

    print("\nModel Performance")
    print(f"MAE:  {mae:.3f}")
    print(f"MSE:  {mse:.3f}")
    print(f"RMSE: {rmse:.3f}")
    print(f"R²:   {r2:.3f}")

    baseline_pred = np.full(len(y_test), np.mean(y_train))

    print("\nBaseline Performance")
    print(f"Baseline MAE: {mean_absolute_error(y_test, baseline_pred):.3f}")
    print(f"Baseline RMSE: {np.sqrt(mean_squared_error(y_test, baseline_pred)):.3f}")

    model = KNN_Regressor(4)
    model.fit(X, y)

    print(f"\nTraining games: {len(X)}")
    print(f"Metadata games: {len(game_ids)}")

    return model, encoders


if __name__ == "__main__":
    db = SessionLocal()

    try:
        train_and_save_model(db)
    finally:
        db.close()