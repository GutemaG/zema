# backend

The Zema lyrics catalog: a [Supabase](https://supabase.com) project (Postgres, API and
Row Level Security), kept in version control and run locally during development.

```text
backend/
  supabase/
    config.toml        local project settings (project ID "zema")
    migrations/        the schema, applied in order; the only source of truth
    tests/database/    pgTAP tests, run with `supabase test db`
    seed.sql           GENERATED from seed/ (see Seed)
  seed/                songs to load: index.json + LRC files
  bench/               timing scripts, run by hand
```

## Requirements

- Docker, running
- Node.js (for `npx`); the Supabase CLI is run with `npx supabase`, nothing to install

The first `start` downloads the Docker images (about 1–2 GB).

## Commands

Run these from `backend/`:

| Command | What it does |
|---------|--------------|
| `npx supabase start` | Starts the local backend and applies the migrations |
| `npx supabase db reset` | Rebuilds the database from the migrations (loses local data) |
| `npx supabase test db` | Runs the pgTAP tests |
| `npx supabase status` | Shows the local URLs and keys |
| `npx supabase stop` | Stops the containers |

Local addresses: API `http://127.0.0.1:54321`, Studio `http://127.0.0.1:54323`,
database `postgresql://postgres:postgres@127.0.0.1:54322/postgres`. The Android
emulator reaches the API at `http://10.0.2.2:54321`.

To run the app against the local backend, from `apps/mobile/`:

```text
tool/backend_env.sh          # writes config/backend.local.json (anon key, gitignored)
flutter run --dart-define-from-file=config/backend.local.json
```

For a real phone, pass your computer's address: `tool/backend_env.sh http://192.168.1.20:54321`.

With Google sign-in set up (`config/google.local.json`, see
[docs/google-sign-in-setup.md](../docs/google-sign-in-setup.md)), add
`--dart-define-from-file=config/google.local.json`, and run `tool/google_env.sh` once
for iOS.

Only Postgres, the API, auth and Studio run locally; realtime, storage, edge functions,
analytics and the mail catcher are turned off in `config.toml` until they are needed.

## Fingerprints

Recordings are found by sound with `identify_audio` (intent 009). To fingerprint
catalog recordings from audio files on your computer (needs ffmpeg; only hashes are
uploaded), from `packages/zema_core/`:

```text
SUPABASE_SERVICE_ROLE_KEY=<from npx supabase status> \
  dart run tool/upload_fingerprints.dart selam-lezih-bet=~/Music/selam.mp3
```

`SUPABASE_URL` defaults to the local backend.

## Google sign-in

Accounts (intent 005) sign in with Google only. The provider is set in `config.toml`
from `supabase/.env`, which is gitignored (see `supabase/.env.example`). Without that
file the backend still starts, but Google tokens are refused. The Google Cloud steps
are in [docs/google-sign-in-setup.md](../docs/google-sign-in-setup.md).

New users get a `profiles` row and the `contributor` role on sign-up (a trigger on
`auth.users`). Users read only their own profile and roles, and can change only their
display name.

Each user has at most one backup (`backups`, a JSON document of at most 2 MB). Users
read only their own, and save it with `save_backup`, which replaces the previous one.
`delete_account` removes the caller's auth user, which also removes their profile,
roles, backup and sessions.

## Rules

- Change the schema only with a new migration file; never edit the database by hand
  in Studio.
- Keys: the app uses only the public anon key. The service (secret) key is for local
  scripts such as the seed, read from `npx supabase status`; never commit any key.
- Every table has Row Level Security on. Listeners can read approved songs only;
  writes go through checked functions (see the migrations).

## Schema

| Table | Holds |
|-------|-------|
| `songs` | Title, transliteration, artist, album, status (draft / approved / rejected), version |
| `sections`, `lines` | A song's verses and choruses, and their lines |
| `play_order` | The sung order of sections (repeats included) |
| `recordings` | Performances of a song: source, artist, duration, offset |
| `sync_timings` | One start time per sung line, per recording |
| `reports` | "Wrong lyrics" reports for moderators |
| `user_roles`, `contributions` | For accounts and contributions (later intents) |

## Seed

To add real songs, use the admin site's Import page (see `docs/admin-website.md`).
The seed is for development: `npx supabase db reset` loads `supabase/seed.sql`, the
songs in `seed/` (an
`index.json` plus one lyrics file per song). To add songs:

1. Put each song's file in `seed/` and add an entry to `seed/index.json`:
   - Plain lyrics, not synced (any file not ending in `.lrc`, e.g. `slug-id.txt`):
     `{"id": "slug-id", "file": "slug-id.txt", "title": "…"}`. A blank line starts
     a new section; a section written again is a repeat, and becomes the chorus.
     People sync it in the app later.
   - Synced lyrics (`slug-id.lrc`): `{"id": "slug-id", "file": "slug-id.lrc",
     "durationMs": 43000}`; title, artist and album come from `[ti:]`, `[ar:]`, `[al:]`.

   Optional on both: `"transliteration"`, `"artist"`, `"album"`, `"genre"`,
   `"year"` (a number), and `"status"`: `approved` (the default), `draft` or
   `rejected`. The entry's values win over the file's.
2. Regenerate: `cd packages/zema_core && dart run tool/generate_seed_sql.dart`
   (bad entries are skipped and listed).
3. Load it locally: `npx supabase db reset`, or keep the data you have with
   `docker exec -i supabase_db_zema psql -U postgres < supabase/seed.sql`.
4. Load it into production: `npx supabase db push --remote --include-seed --dry-run`, then
   without `--dry-run`.

`seed.sql` only adds songs whose id isn't in the database yet: a song already there,
however it got there, is left as it is, so edits and syncs made in the app survive a
re-run (to change a seeded song, edit it in the app or admin site). Only the service
role may call `seed_song`. The app reads a song with `get_song(id)`, in the JSON shape
`zema_core` uses, and the list of approved songs (without lyrics) with `song_index()`.

The three songs there now are placeholders written for Zema to test synced lyrics; they
need review by a native speaker before any release.

## Search

`search_songs(query)` searches approved songs by title, transliteration, artist and
lyric line, with the same spelling folds and transliteration matching as the app.
The rules are generated from `zema_core`, never edited by hand:

```text
cd packages/zema_core && dart run tool/generate_search_sql.dart
```

This rewrites `migrations/20261029020000_search_rules.sql` and the parity test
`tests/database/004_search_parity.test.sql` (zema_core's own answers for the same
inputs). A Dart test fails if either file is stale. `bench/search_bench.sql` times the
search on 5,000 synthetic songs.

A song's `version` increases whenever its text, sections, recordings or timings change,
so phones know when their cached copy is out of date.
