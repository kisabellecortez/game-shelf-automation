import Link from "next/link";
import Image from "next/image";

export default function Navbar() {
    return (
        <nav style={{
            display: "flex",
            justifyContent: "center",
            alignItems: "center",
            gap: "32px",
            padding: "14px 28px",

            backgroundColor: "rgba(34, 34, 34, 0.8)",
            backdropFilter: "blur(12px)",
            WebkitBackdropFilter: "blur(12px)",

            borderRadius: "50px",
            border: "1px solid rgba(255, 255, 255, 0.15)",

            position: "fixed",
            bottom: "24px",
            left: "50%",
            transform: "translateX(-50%)",
            zIndex: 99999,

            boxShadow: "0 4px 20px rgba(0, 0, 0, 0.3)",
        }}>

            <Link href="/library" aria-label="Library">
                <Image
                    src="/book-solid-full.svg"
                    alt=""
                    width={24}
                    height={24}
                />
            </Link>

            <Link href="/" aria-label="Home">
                <Image
                    src="/gamepad-solid-full.svg"
                    alt=""
                    width={24}
                    height={24}
                />
            </Link>
            
            <Link href="/recommendations" aria-label="Recommendations">
                <Image
                    src="/wand-magic-sparkles-solid-full.svg"
                    alt=""
                    width={24}
                    height={24}
                />
            </Link>

            <Link href="/search" aria-label="Search">
                <Image
                    src="/magnifying-glass-solid-full.svg"
                    alt=""
                    width={24}
                    height={24}
                />
            </Link>

        </nav>
    );
}