# Updates since build 2

What changed after version 1.0.0, build 2 (December 11, 2026). These changes are not
published yet.

## New

- **Time lyrics from a YouTube video.** Contribute → A YouTube link now has a sync step:
  the video plays in YouTube's own player, and you tap as each line starts.
- **Time lyrics with the YouTube app** (Android only). A small window at the bottom of
  the screen shows the next line and a button to tap. It waits during ads and asks when
  another video is playing.
- **Your own lyrics float right away.** Lyrics you wrote for a YouTube video show over
  that video on your phone, before they are sent or approved.
- **Home says why nothing floats.** One card appears when a permission is missing,
  another when Zema has no lyrics for the video, with Find the song and Add lyrics.

## Changed

- "New lyrics from the community" is gone from Home.
- Zema explains what Notification access is for before it opens Android's settings.
- Songs with several recordings float with one that has timings, a YouTube one first.
- YouTube titles and pictures kept on the phone are deleted after 30 days.
- The privacy policy and terms now cover YouTube's player.
- All new texts are in English, Amharic, Afaan Oromo and Tigrinya.

## Fixed

- A song paused in Zema no longer floats its lyrics over another app's video.

## Before publishing

1. Apply `backend/supabase/migrations/20261216000000_sync_youtube.sql` to the live
   server. Until then it refuses timings for YouTube videos.
2. Deploy the privacy and terms pages (`apps/admin/tool/deploy.sh`).
3. Raise the build number in `apps/mobile/pubspec.yaml` to `1.0.0+3`, then build the app
   bundle (see [play-store.md](play-store.md), section 3).
4. Decide on YouTube's "made for kids" check ([play-store.md](play-store.md), section 9).
5. Have a speaker check the new Amharic, Afaan Oromo and Tigrinya texts.

## Tested

- 1,597 app tests and the 89 database tests for contributions pass.
- On an Android emulator with the real YouTube app: both ways of timing, floating lyrics
  and the Home cards. The release build was checked for Home, floating lyrics and the
  YouTube player.
- **Not tested:** a real phone, iOS, and sending a timed YouTube song to the live server.

## "What's new" for Google Play

```
• Add lyrics from a YouTube video: play it and tap as each line starts
• Lyrics you add float over the video right away on your phone
• Home tells you when a song has no lyrics yet, or a permission is missing
• Fixed: lyrics of a paused song showing over other videos
```
