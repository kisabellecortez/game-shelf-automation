"use client";

import Image from "next/image";
import { useState, useEffect } from 'react';
import Link from 'next/link';

interface GameRecommendation {
    igdb_game_id: number;
    name: string;
    summary: string;
    storyline: string;
    cover_image_id: number;
    genres: string[];
    platforms: string[];
    themes: string[];
    game_modes: string[];
    first_release_date: string;
    igdb_rating: number;
    aggregated_rating: number;
    game_type_id: number;
}

export default function Home() {
  const [loading, setLoading] = useState<boolean>(true);
  const [recommendedGames, setrecommendedGames] = useState<GameRecommendation[]>([]);
  
  useEffect(() => {
    async function loadrecommendedGames() {
      try {
        const res = await fetch("http://127.0.0.1:8000/games/recommendations");
        const data: GameRecommendation[] = await res.json();
        setrecommendedGames(data);
      }

      catch {
        console.log("Couldn't fetch games.");
      }

      finally {
        setLoading(false);
      }
    }

    loadrecommendedGames();
  }, [])

  return (
    <div style={{
      minHeight: "100vh",
      backgroundColor: "#121212",
      color: "#FFFFFF",
      padding: "32px 20px 100px",
    }}>
      <main style={{
        maxWidth: "1000px",
        margin: "0 auto",
      }}>
        <h1 style={{
          fontSize: "32px",
          fontWeight: "bold",
          marginBottom: "32px",
        }}>
          Recommended
        </h1>

        <div style={{
          width: "100%",
          rowGap: "15px",
          justifyItems: "left",
        }}>
          {recommendedGames.map((game) => (
            <Link
              key={game.igdb_game_id}
              href={`/igdb_games/${game.igdb_game_id}`}
              style={{
                  display: "flex",
                  justifyContent: "center",
              }}
            >
                <Image
                    src={`https://images.igdb.com/igdb/image/upload/t_cover_big/${game.cover_image_id}.jpg`}
                    alt={game.name}
                    width={160}
                    height={213}
                />

                <h2>{game.name}</h2>

                <p>{(game.aggregated_rating / 10).toFixed(1)}</p>
                <p>{(game.igdb_rating / 10).toFixed(1)}</p>
            </Link>
          ))}
        </div>
      </main>
    </div>
  );
}
