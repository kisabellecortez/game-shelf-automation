"use client"

import { useState } from "react";

interface RetrieveButtonProps {
    gameId: number;
}

export default function RetrieveButton({ gameId }: RetrieveButtonProps) {
    const [loading, setLoading] = useState(false);
    const [message, setMessage] = useState("");

    const handleRetrieve = async() => {
        setLoading(true);
        setMessage("");

        try {
            const response = await fetch(
                `http://127.0.0.1:8000/games/${gameId}/retrieve`,
                {
                    method: "POST",
                    headers: {
                        "Content-Type": "application/json"
                    }
                }
            );

            const data = await response.json();

            if(!response.ok) {
                throw new Error(data.detail || "Failed to retrieve game.");
            }

            console.log(data);
            setMessage("Game retrieval successful.");
        } 

        catch(error) {
            console.error("Error retrieving game: ", error);

            setMessage(
                error instanceof Error 
                    ? error.message: "An unexpected error occurred."
            );
        }

        finally {
            setLoading(false);
        };
    }

    return (
        <div>
            <button
                className="retrieve-button"
                onClick={handleRetrieve}
                disabled={loading}
            >
                {loading ? "Retrieving..." : "Retrieve"}
            </button>

            {message && <p>{message}</p>}
        </div>
    )
}