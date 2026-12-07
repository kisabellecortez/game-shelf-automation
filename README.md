# Game Shelf Automation

A personal full-stack and embedded systems project that I built to automate my physical video game shelf.

By combining a web application, machine learning, and custom hardware, I'm developing a system that connects my digital game library to a physical, motorized shelf. 

The project brings together my interests in **full-stack software development, machine learning, robotics, and embedded systems**.

## Tech Stack

| Category | Technologies |
|---|---|
| Frontend | React, TypeScript, CSS |
| Backend | Python, FastAPI, REST APIs |
| Database | PostgreSQL, SQLAlchemy |
| Machine Learning | Scikit-learn, Pandas, NumPy, Joblib |
| External APIs | IGDB API, Twitch Authentication |
| Embedded Systems | ESP32-S3, C/C++ |
| Hardware | Stepper Motors, PID Control |
| CAD & Prototyping | Fusion 360, OpenSCAD, 3D Printing |
| Deployment | Railway |

## Features

### Game Collection Management
I built a web application to manage and organize my personal video game collection.

- Track games using customizable statuses: Backlog, Finished, Abandoned, and Endless.
- Integrate with the [IGDB API](https://www.igdb.com/api) to retrieve game information, cover artwork, genres, platforms, themes, and other metadata.
- View detailed information and ratings for individual games.
- Associate games with physical shelf locations to support automated retrieval.

### Machine Learning Recommendations
I developed a content-based recommendation engine to discover games based on my existing collection and explicitly provided ratings.

- Extract game metadata to represent similarities between titles.
- Use `MultiLabelBinarizer` to encode categorical game attributes.
- Apply cosine similarity to identify similar games.
- Implement a custom K-Nearest Neighbors regression model to predict ratings for games I haven't played.
- Assign feature weights to prioritize different aspects of game similarity:

| Game Attribute | Weight |
|---|---:|
| Genres | 3.0 |
| Themes | 3.0 |
| Platforms | 2.5 |
| Game Modes | 1.0 |
| Player Perspectives | 0.5 |

### Automated Physical Game Retrieval
I developed a motorized retrieval system that connects my digital game collection to my physical shelf using a linear rail.

- Use an ESP32 microcontroller for hardware communication.
- Implement stepper motor control with PID feedback.
- Design a rack-and-pinion mechanism for controlled movement.
- Create custom 3D-printed gears and mechanical components.
- Connect the backend to the embedded system to translate a selected game into a physical retrieval request.

### Mechanical Design & Prototyping
I designed custom mechanical components for the physical game retrieval system.

- Model mechanical components using Fusion 360 and OpenSCAD.
- Design custom gears, pulleys, and mounting components.
- Prototype mechanical assemblies through 3D printing.
- Experiment with motor-driven mechanisms and mechanical positioning.

## System Architecture

The project consists of three main components:

```text
game-shelf-automation/
│
├── game-shelf-automation-app/
│   └── React Frontend
│       ├── Game Collection
│       ├── Game Details
│       └── ML Recommendations
│
├── game-shelf-automation-api/
│   └── FastAPI Backend
│       ├── REST API Endpoints
│       ├── PostgreSQL Integration
│       ├── IGDB API Integration
│       ├── Recommendation Engine
│       └── Hardware Communication
│
└── embedded_system/
    └── Hardware & CAD Designs
        ├── ESP32-S3
        ├── Motor Control
        └── 3D-Printed Components
```

### How It Works

```text
       My Game Collection
               |
               v
        React Frontend
               |
               v
         FastAPI Backend
               |
       +-------+-------+
       |               |
       v               v
   PostgreSQL        IGDB API
       |
       v
  Recommendation Engine
       |
       v
  Select Game to Retrieve
       |
       v
 Hardware Communication
       |
       v
      ESP32-S3
       |
       v
  Motorized Mechanism
       |
       v
  Physical Game Retrieval
```

## Getting Started

### Prerequisites

- Python 3.10+
- Node.js and npm
- PostgreSQL
- IGDB API credentials

### Clone the Repository

```bash
git clone https://github.com/kisabellecortez/game-shelf-automation.git

cd game-shelf-automation
```

### Backend Setup

```bash
cd game-shelf-automation-api

python -m venv venv

pip install -r requirements.txt
```

Create a `.env` file and configure the following environment variables:

```env
PGHOST=localhost
PGPORT=5432
PGDATABASE=your_database
PGUSER=your_username
PGPASSWORD=your_password

TWITCH_CLIENT_ID=your_client_id
TWITCH_CLIENT_SECRET=your_client_secret
```

Start the FastAPI server using the configured application entry point:

```bash
uvicorn main:app --reload
```

### Frontend Setup

```bash
cd game-shelf-automation-app

npm install

npm run dev
```