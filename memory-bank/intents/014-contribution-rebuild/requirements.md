---
intent: 014-contribution-rebuild
phase: inception
status: requirements-defined
created: 2026-12-08T10:00:00Z
updated: 2026-12-08T10:00:00Z
---

# Requirements: Rebuild Contributions

> Source: product owner, 2026-12-08, after a review of today's flow (edits delete
> syncs, the last approval silently wins, everything waits for a moderator) and
> research on Musixmatch, Genius, MusicBrainz, Wikipedia and Discogs.

## Intent Overview

Replace "every contribution waits for a moderator" with a flow that runs itself:
- Trusted people's edits go live at once and can be undone.
- Newcomers' edits go live on their own after a short wait, unless someone objects.
- A song's parts lock once they are complete; problems found later come in as
  reports and change requests.
- Points show people's standing and move them between levels.
- Admins only step in for what the rules can't settle.

Easy for users comes first.

## Business Goals

| Goal | Success Metric | Priority |
|------|----------------|----------|
| Little admin work | At most 1 in 10 contributions needs a person to decide | Must |
| No lost work | No edit silently overwrites or deletes another's; every change can be undone | Must |
| Fast for good contributors | A trusted edit is in other phones' catalog at once | Must |
| Easy | Sending is the same few taps as today; the app says plainly when an edit goes live | Must |

## Functional Requirements

### FR-1: Parts with history
- A song is made of **parts**:
  - its lyrics: text, sections, play order and details;
  - one sync per recording;
  - one translation per language.

  Splitting a song document into parts and joining them back gives the same document.
- Each change makes a new **revision** of one part. A revision records:
  - the part and its number;
  - the revision it was based on;
  - the author and the time;
  - the source: an edit, an undo, or the move from today's data;
  - the content.
- Phones get the current revision of each part. `get_song` serves the same document
  shape as today.
- Nothing is deleted.

### FR-2: Levels
| Level | How it's reached |
|---|---|
| **New** | Everyone at sign-up. |
| **Trusted** | Automatically: at least 50 points, at least 5 accepted edits, and at most 20% of the last 20 edits undone or rejected. Lost automatically when that stops holding. |
| **Reviewer** | Appointed by an admin. Today's moderators become Reviewers. |
| **Admin** | As today. |

The Dart rules in `zema_core` and the backend's rules give the same answers; a test
runs both on the same cases.

### FR-3: Publishing
- Edits from Trusted users and above to an **open** part go live at once.
- New users' edits wait **3 days**:
  - Trusted users and Reviewers can see them and object, with a note. An objection
    sends the edit to a Reviewer.
  - With no objection, they go live on their own.
- An edit whose base revision is no longer current never goes live on its own. A
  person decides, with both versions shown.
- A new song whose title and artist match an existing song waits for a person,
  whoever sent it.
- The backend's checks (today's `contributionErrors` rules) run on send and again on
  publish.
- Today's limits stay: 20 open contributions and 30 a day.

### FR-4: Lyrics and syncs stay together
- A sync belongs to the lyrics revision it was made for.
- When a lyrics edit changes the number of sung lines:
  - the old sync is kept and marked **needs re-sync**;
  - it goes on the wanted list;
  - the player shows the lyrics unsynced until someone syncs it again.
- Edits that keep the same number of lines keep the sync.

### FR-5: Locks
- A part **locks on its own** when it is complete and stable:
  - lyrics: at least one sync, no change for 14 days, and no open report;
  - a sync or a translation: no change for 14 days.
- Reviewers can lock or unlock any part at once.
- A locked part takes only **change requests**, decided by a Reviewer. Trusted users
  can't edit it directly.
- In the app, Edit on a locked part says that changes go to a reviewer, then opens
  the same editor. Its review step shows the current and proposed lines side by side:
  kept, changed, added and removed.
- Syncing a recording that has no sync stays open even when the lyrics are locked;
  it is sent as an ordinary edit.

### FR-6: Reports
- Anyone can report a problem from the lyrics menu, without an account. They pick
  what's wrong (the words, the timing, the translation, or the wrong song) and can
  add a note. Reports are limited per install.
- When 3 different installs report a locked part, it **unlocks** for Trusted users
  and goes on the wanted list. If no one fixes it within 7 days, it goes to a
  Reviewer.
- Signed-in Trusted users see a song's reports, with an Edit button to fix them.
- A report is **confirmed** when a fix for it is accepted, or when a Reviewer agrees
  with it. The author of the reported revision then loses points. Unconfirmed
  reports cost nothing.

### FR-7: Points and Profile
- Points come only from accepted work, recorded in a ledger: user, points, reason,
  part and revision.

  | Outcome | Points |
  |---|---|
  | New lyrics | +10 |
  | A sync | +10 |
  | A translation | +5 |
  | A correction | +2 |
  | An edit undone or rejected | −5 |
  | A confirmed report | −5 |

- Profile shows the user's points, their level and, for New users, what's left to
  reach Trusted. A points list shows each entry's reason, song and points.
- Points are not the whole system: a level also needs accepted edits and a low undo
  rate.

### FR-8: Wanted list
- Contribute has a Wanted section:
  1. The user's own library tracks without lyrics come first.
  2. Then catalog songs that need a sync or a re-sync, reported parts that were
     unlocked, and missing translations into the app's language. These are ranked
     by how often each song is fetched.
- Tapping an item opens the right editor: new song, sync, lyrics or translation.
- The server keeps one count of fetches per song per day, with no user or install.

### FR-9: Sending and status in the app
- The review step says in one line what Send will do: "live now", "live in 3 days"
  or "sent to a reviewer".
- My Contributions shows each item's status, with the note if there is one:
  - Live
  - Waiting, with the day it goes live
  - With a reviewer
  - Undone
  - Rejected
- The app tells the user when an edit goes live, is objected to or is undone, the
  same way it tells them about reviews today.
- When an edit goes live, the user's own copy is replaced by the catalog's, as an
  approval does today.

### FR-10: Undo and history
- Each part's history lists its revisions newest first, with author name, time and
  source.
- A Reviewer can undo any revision. Undo adds a new revision that restores the one
  before, marks the undone revision, and records the outcome for its author.
- A Trusted user can undo their own last revision within 24 hours, but no one
  else's.
- **Recent changes** lists the latest live revisions across all songs, newest first,
  with what changed.

### FR-11: Review tools
The admin site and the app's review screen show the same short queue. It holds only:
- objections to waiting edits;
- change requests, shown side by side;
- edits based on an outdated revision, with both versions shown;
- possible duplicate songs;
- reports that no one fixed within 7 days.

They also have:
- a **recent changes** page with Undo, which opens a part's history;
- each part's state on its song, with Lock and Unlock.

### FR-12: Moving over
- Each part of today's approved songs becomes revision 1, with the source "move" and
  the original author when known. `get_song` returns the same documents before and
  after the move.
- Pending contributions stay pending under the new rules; their 3-day wait starts on
  the day of the move.
- Each user's approved and rejected history gives their starting points and level.
- Moderators become Reviewers.

## Non-Functional Requirements

| Area | Requirement |
|------|-------------|
| Portability | Rules live in plain Postgres functions and `zema_core`, with no Supabase-only features, to avoid lock-in. Timed work (publishing waited edits, auto-locking, re-checking levels) runs as one `tick()` function called by a plain cron every 15 minutes. |
| Tuning | The thresholds (3 days, 14 days, 3 reports, 7 days, 50 points, the points per outcome) live in one settings table; the app reads them from there. |
| Abuse | New users' edits never go live without the wait. Reports are limited per install. |
| Speed | Sending and undoing take under 500 ms; a part's history loads in under 300 ms. |
| Offline | Drafts and the user's own copy work offline, as today. |

## Constraints

- The production database is only changed after the owner confirms; the same goes
  for redeploying the admin site.
- All app text goes through l10n (en/am/om/ti).
- The contribution editor, drafts and the sync editor stay; what changes is what
  happens after Send.

## Out of Scope

Voting, verified artists, paid tasks or missions, comments on items, and
leaderboards.

## Open Questions

| Question | Resolution |
|----------|------------|
| Who decides when a New user's edit waits | No one, unless someone objects: it goes live after 3 days |
| Are the thresholds right | Start with these; tune them in the settings table without code |
