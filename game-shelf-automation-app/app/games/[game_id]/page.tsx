import Image from "next/image";
import { Suspense } from "react";

interface GamePageProps {
    params: Promise<{
        game_id: string;
    }>;
}

interface Game {
    id: number;
    igdb_game_id: number;
    status: string;
    rating: number | null;
    platform: string;
    shelf_location_id: number | null;
    shelf_order_number: number | null;
    name: string;
    summary: string;
    storyline: string | null;
    cover_image_id: string;
    genres: string[];
    themes: string[];
}

export default function GamePage({ params }: GamePageProps) {
    return (
        <Suspense fallback={<p>Loading game details...</p>}>
            <GameDetails params={params} />
        </Suspense>
    );
}

async function GameDetails({ params }: GamePageProps) {
    const { game_id } = await params;

    const response = await fetch(
        `http://127.0.0.1:8000/games/${game_id}`,
        {
            cache: "no-store"
        }
    );

    if (!response.ok) {
        throw new Error("Failed to fetch game.");
    }

    const game: Game = await response.json();

    const handleRetrieve = async () => {
        try {
            const response = await fetch(
                `http://127.0.0.1:8000/games/${game.id}/retrieve`,
                {
                    method: "POST",
                    headers: {
                        "Content-Type": "application/json"
                    }
                }
            );

            if (!response.ok) {
                throw new Error("Failed to retrieve game");
            }

            const data = await response.json();
            console.log(data);

        } catch (error) {
            console.error("Error retrieving game:", error);
        }
    };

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
                <div>
                    <div style={{
                        display: "flex",
                        flexDirection: "column",
                        alignItems: "center",
                    }}>
                        <Image
                            src={`https://images.igdb.com/igdb/image/upload/t_cover_big/${game.cover_image_id}.jpg`}
                            alt={game.name}
                            width={264}
                            height={352}
                        />

                        <h2 style={{
                            textAlign: "center",
                            marginTop: "16px",
                        }}>
                            {game.name}
                        </h2>
                    </div>
                    
                    {game.shelf_location_id && (
                        <button
                            className="retrieve-button"
                            onClick={handleRetrieve}
                        >
                            Retrieve
                        </button>
                    )}

                    <p>{game.summary}</p>
                    <p>{game.storyline}</p>
                    <p>Status: {game.status}</p>
                    <p>Rating: {game.rating ?? "Not rated"}</p>

                    <section>
                        <div style={{ display: "flex", flexWrap: "wrap", gap: "8px" }}>
                            {game.genres.map((genre) => (
                                <span key={genre} className="tag">
                                    {genre}
                                </span>
                            ))}
                        </div>
                    </section>

                    <section>
                        <div style={{ display: "flex", flexWrap: "wrap", gap: "8px" }}>
                            {game.themes.map((theme) => (
                                <span key={theme} className="tag">
                                    {theme}
                                </span>
                            ))}
                        </div>
                    </section>
                </div>
            </main>
        </div>
    );
}