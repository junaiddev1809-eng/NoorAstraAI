# AstraVeda Backend

Node.js API for real natal/transit astrology + Gemini Vision palm readings.

## Setup

1. Copy env file and add your key from [Google AI Studio](https://aistudio.google.com/apikey):

```bash
cp .env.example .env
```

2. Install & run:

```bash
npm install
npm run dev
```

Server: `http://localhost:3000`

## Endpoints

| Method | Path | Purpose |
|--------|------|---------|
| GET | `/api/health` | Health + Gemini status |
| POST | `/api/profile` | Create profile + natal chart + daily guidance |
| GET | `/api/profile/:id` | Fetch profile |
| GET | `/api/profile/:id/guidance` | Refresh today's guidance |
| POST | `/api/chart/natal` | Compute natal chart only |
| GET | `/api/chart/:profileId` | Cosmic Map payload |
| POST | `/api/guide/chat` | Tradition-aware AI Guide |
| POST | `/api/palm/analyze` | Gemini Vision palm reading (`image` file or `imageBase64`) |
| GET | `/api/palm/:id` | Fetch palm reading |

## Example: create profile

```bash
curl -X POST http://localhost:3000/api/profile ^
  -H "Content-Type: application/json" ^
  -d "{\"fullName\":\"Alex Rivera\",\"dateOfBirth\":\"May 14, 1994\",\"birthTime\":\"06:42 AM\",\"placeOfBirth\":\"San Francisco, CA\",\"tradition\":\"Hindu / Vedic\"}"
```

## Example: palm scan

```bash
curl -X POST http://localhost:3000/api/palm/analyze ^
  -F "image=@palm.jpg" ^
  -F "hand=left" ^
  -F "tradition=Hindu / Vedic"
```

Without `GEMINI_API_KEY`, chart math still works; palm/AI guide return structured fallbacks.
