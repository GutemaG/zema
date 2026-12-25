# Admin website

`apps/admin`: moderators sign in with Google and review contributions, fingerprints,
track prints and reports, and hide or restore songs. Only accounts with the moderator or admin role get
in; grant it with `backend/scripts/moderator.sh grant <email>`.

## Importing songs

The **Import** page adds songs in bulk from CSV, Excel (.xlsx) or JSON (one row
per song: `title` and `lyrics`, optionally `artist`, `album`, `genre`, `year`,
`transliteration`, `duration`, `id`), or from .lrc and .txt files. It shows every
row and its problems first; Import then adds the ready ones, approved, through
`import_songs`. A song already in the catalog (same id, or same title and artist)
is left as it is, so the same file can be imported again; with **Replace lyrics**
it gets the file's title, artist and lyrics as a new lyrics revision (undoable,
like an edit; syncs that no longer fit wait for a re-sync, translations and
recordings stay), unless they are the same or its lyrics are locked. Give rows a
fixed `id` so a later import finds the same songs even after a title changes. "Download a template"
gives a CSV to start from.

## One-time setup

1. **Google Cloud console** → the **web** OAuth client → *Authorized redirect URIs*: add
   `https://iwwhqgkppytoxqlqlogg.supabase.co/auth/v1/callback` (and
   `http://127.0.0.1:54321/auth/v1/callback` for the local backend). The site signs in
   through Supabase's redirect, unlike the app.
2. **Supabase dashboard** → Authentication → Sign In / Providers → Google: the web client
   ID and its secret are filled in.
3. **Supabase dashboard** → Authentication → URL Configuration → *Redirect URLs*: add
   `https://zema-admin.pages.dev/**` and `http://localhost:8765/**`.
4. **Cloudflare**: `npx wrangler login`, then the first `tool/deploy.sh` creates the
   `zema-admin` Pages project (`ZEMA_ADMIN_PROJECT` picks another name; update step 3).

## Deploying

    cd apps/admin && tool/deploy.sh

It builds with `apps/mobile/config/backend.prod.local.json` (URL and anon key only) and
uploads `build/web`. Deploying on push waits for CI on GitHub.

## Public pages

The same site serves pages anyone can open, made on request by Cloudflare Pages
Functions (`functions/`, with the logic in `site/`), without Flutter:

- `/s/<song id>`: a song's lyrics and its YouTube video. When that video is timed, the
  lyrics follow it. A timing made for a phone file is never used for a video.
- `/songs`: the newest songs, `?video=1` those with a video, `?q=` search.

They read the public tables with the anon key (not `get_song`, which counts fetches for
"wanted songs") and are cached for 10 minutes. They carry `noindex`, so search engines
leave them out: remove it in `site/pages.js` once Zema has its own domain and the right
to publish the lyrics. Colours and type are in `web/site/site.css`.

`/s/…` links open in the app: `web/.well-known/assetlinks.json` lists the keys Zema is
signed with (see [play-store.md](play-store.md) §5), and the address is also in
`AndroidManifest.xml` and `apps/mobile/lib/app/links.dart`.

Test: `node --test site/*.test.js`. Run them locally, after a `flutter build web`:

    node tool/site_config.mjs ../mobile/config/backend.prod.local.json
    npx wrangler pages dev build/web

## Running locally

    cd apps/admin
    flutter run -d chrome --web-port 8765 --dart-define-from-file=../mobile/config/backend.local.json

`backend.local.json` points at the emulator's address (`10.0.2.2`); for Chrome use
`http://127.0.0.1:54321` as `ZEMA_BACKEND_URL`.
