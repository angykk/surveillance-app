# server

The KeepWatch backend: a Flask + Flask-SocketIO app that handles sign-in checks, household/camera pairing, motion events, clips, and LiveKit room tokens. See the [repo README](../README.md) for the full setup (Supabase project, LiveKit, mobile app) and how the pieces fit together.

## Running it

```
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env   # then fill in SUPABASE_URL and either SQLITE_PATH or SUPABASE_KEY
python app.py
```

Listens on `0.0.0.0:5050`. For production, run it behind `gunicorn` via `wsgi.py` instead of `python app.py`.

## Modules

- `app.py` — app factory (`create_app`); reads config from the environment (see `.env.example`), wires up storage (SQLite or Supabase) and registers the blueprints and Socket.IO handlers.
- `auth.py` — verifies the Supabase Auth JWT on each request/socket connection (JWKS for asymmetric-key projects, `SUPABASE_JWT_SECRET` for legacy HS256 ones).
- `db.py` / `sqlite_client.py` — a small client abstraction so the rest of the code doesn't care whether data lives in Supabase Postgres or the local SQLite file.
- `households.py` — HTTP routes for households, device pairing (`/devices/pair`), and invites (`/households/<id>/invites`, `/invites/accept`).
- `motion.py` — HTTP routes for motion events and their clips/thumbnails (upload, mark-done, signed clip URL, delete).
- `clip_storage.py` — uploads/signs clip and thumbnail URLs, either against Supabase Storage (`clips` bucket) or the local `data/recordings/` tree.
- `signaling.py` — Socket.IO events that coordinate a live session: `watch-camera`/`stop-watching`, `camera-controls`/`camera-control` (mic, torch, lens flip), `camera-health`, `camera-stopping`, and the `motion-start`/`motion-label`/`motion-end` sequence a camera emits.
- `livekit_rooms.py` — issues LiveKit room tokens, scoped to the household that owns the camera.
- `camera_health.py` — tracks battery/thermal state per device and figures out when to raise an offline/battery/heat alert.
- `retention.py` — the hourly sweep that deletes motion events (and their clips) older than `RETENTION_DAYS`.
- `supabase/schema.sql` — the Postgres schema, RLS policies, and the `clips` Storage bucket. Safe to re-run.

## Tests

```
pip install -r requirements-dev.txt
python -m pytest
```

Tests run against the SQLite backend (via `tests/conftest.py` fixtures), so no Supabase project is needed.
