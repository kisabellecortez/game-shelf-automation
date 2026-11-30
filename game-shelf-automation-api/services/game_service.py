from sqlalchemy.orm import Session
from repositories import game_repository

def get_all_games(db: Session):
    return game_repository.get_all_games(db)


def get_shelf_games(db: Session):
    return game_repository.get_shelf_games(db)


def get_game_by_id(db: Session, game_id: int):
    return game_repository.get_game_by_id(db, game_id)


def get_games_by_status(db: Session, status: str):
    return game_repository.get_games_by_status(db, status)