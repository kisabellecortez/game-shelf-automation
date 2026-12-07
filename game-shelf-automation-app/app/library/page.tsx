"use client";

import Image from "next/image";
import { useState, useEffect } from 'react';
import Link from 'next/link';

interface GameIcon {
  id: number;
  igdb_game_id: number;
  name: string;
  cover_image_id: number;
}

export default function Home() {
  const [loading, setLoading] = useState<boolean>(true);
  const [shelfGames, setShelfGames] = useState<GameIcon[]>([]);
  
  useEffect(() => {
    async function loadShelfGames() {
      try {
        const res = await fetch("http://127.0.0.1:8000/games/shelf");
        const data: GameIcon[] = await res.json();
        setShelfGames(data);
      }

      catch {
        console.log("Couldn't fetch games.");
      }

      finally {
        setLoading(false);
      }
    }

    loadShelfGames();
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
          Library
        </h1>

        <div style={{
          display: "grid",
          gridTemplateColumns: "repeat(2, 1fr)",
          width: "100%",
          rowGap: "15px",
          justifyItems: "center",
        }}>
          {shelfGames.map((game) => (
            <Link
              key={game.id}
              href={`/games/${game.igdb_game_id}`}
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
            </Link>
          ))}
        </div>
      </main>
    </div>
  );
}
