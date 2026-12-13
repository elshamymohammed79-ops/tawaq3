# Proposed FastAPI contract

The workspace has no backend implementation or API schema. These routes and
field names are proposals for the backend team to confirm before integration.
The app uses a built-in mock repository by default.

To use a compatible Postman Mock Server or backend, run with
`--dart-define=USE_MOCK_DATA=false` and configure the service origin with
`--dart-define=API_BASE_URL=https://...`.

## Team data

- `GET /teams` returns a bare array of team objects:
  `{ "id": "arsenal", "name": "Arsenal", "short_name": "ARS" }`.
- `GET /teams/{team_id}/statistics` returns:
  `matches_played`, `wins`, `draws`, `losses`, `goals_scored`,
  `goals_conceded`, and `win_rate`.
- `GET /teams/{team_id}/matches?limit=5` returns the latest match records
  with `home_team_id`, `away_team_id`, `home_goals`, `away_goals`, and `date`.
- `GET /matches/head-to-head?home_team_id=...&away_team_id=...&limit=5`
  returns the latest pre-match historical entries with `home_goals`,
  `away_goals`, and `date`, as well as `home_team_id` and `away_team_id` for
  each historical match.

The default mock repository provides 20 selectable teams, team statistics,
recent matches, and head-to-head examples with zero, three, or five meetings
so the UI can demonstrate the corresponding data states. These values are
illustrative, not live match records.

## Prediction

- `POST /predictions` request:
  `{ "home_team_id": "...", "away_team_id": "..." }`.
- Response:
  `{ "home_win_probability": 0.55, "draw_probability": 0.25,
  "away_win_probability": 0.20, "predicted_outcome": "home_win" }`.

Only team identifiers are submitted as prediction inputs. Results or scores
from the match being predicted must never be sent.
