# Publishing on Google Play

What's needed to put Zema on Google Play, and draft texts for Play Console's forms.

## 1. Release key (once)

Make the upload key and keep it **outside git** and backed up (password manager +
an offline copy):

```
keytool -genkeypair -v -keystore ~/keys/zema-upload.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias upload
```

Create `apps/mobile/android/key.properties` (git ignores it):

```
storeFile=/Users/<you>/keys/zema-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Without that file, release builds fall back to the debug key, which works for testing
but Play rejects.

Enrol in **Play App Signing** when creating the app. Google then signs what users
download; the upload key only proves uploads come from you, and Google can reset it if
lost.

## 2. Google sign-in

Get the SHA-1 of both keys:

- upload key: `keytool -list -v -keystore ~/keys/zema-upload.jks -alias upload`
- app signing key: Play Console → Test and release → App integrity → App signing

Add **each** as an Android OAuth client (package `com.zemaapp.zema`) in the same Google
Cloud project as the existing clients. Without the app signing key's SHA-1, sign-in
fails in the Play version only.

## 3. Build

Raise the build number in `apps/mobile/pubspec.yaml` (`1.0.0+1` → `1.0.0+2`, …) for
every upload, then from `apps/mobile`:

```
flutter build appbundle --release \
  --dart-define-from-file=config/backend.prod.local.json \
  --dart-define-from-file=config/google.local.json
```

Upload `build/app/outputs/bundle/release/app-release.aab`.

## 4. Account and testing

- Verify the developer identity in Play Console.
- New personal accounts must run a **closed test with at least 12 testers, opted in
  for 14 days in a row**, before production access. Start this first.

## 5. Web pages

Served with the admin website (static files in `apps/admin/web/`, published by
`apps/admin/tool/deploy.sh`), and linked from the app's Settings → About:

- Privacy policy: https://zema-admin.pages.dev/privacy
- Terms of use: https://zema-admin.pages.dev/terms
- Account deletion: https://zema-admin.pages.dev/delete-account

Replace `CONTACT_EMAIL` in the three pages with the support address before deploying.
If the site moves to its own domain, update these, `apps/mobile/lib/app/links.dart` and
the link filter in `AndroidManifest.xml`. Links already shared use the old address, so
keep it redirecting.

**Song links** open in the app only if `apps/admin/web/.well-known/assetlinks.json` lists
the key it was signed with. It has the upload key. Once the app is in Play Console, add
the **app signing key's SHA-256** (App integrity → App signing) as a second entry in
`sha256_cert_fingerprints` and deploy, or links open the browser in the Play version.

## 6. Play Console forms

**App content:** privacy policy URL, ads = none, content rating questionnaire, target
audience (not for children), news app = no, government app = no.

**Data safety** (draft):

| Data | Collected | Why | Shared |
|---|---|---|---|
| Email, name (Google account) | Yes, optional (only when signed in) | Account | No |
| User IDs | Yes | Account, contributions | No |
| Device or other IDs | Yes: a random install ID, stored hashed | Fraud prevention (report, feedback and lookup limits) | No |
| Backup (track list, favorites, playlists, settings) | Yes, optional | Backup | No |
| Lyrics, translations, edits | Yes | App function (user content, shown publicly) | No |
| Feedback: message, optional email or phone, app version, phone system, language, and crash details the listener leaves ticked | Yes, optional (Settings → Send feedback) | App functionality, developer communications | No |
| Audio | **No**: the recording stays on the phone; only fingerprints (hashes that can't be turned back into sound) are sent | | |
| Music files | No: read on the phone only | | |
| Notifications | No: only media title and position are read, on the phone | | |

Data is encrypted in transit; users can delete their account in the app.

**Foreground services** (each needs a short video of the feature):

- *Microphone*: "Keep listening identifies the mezmur playing around the user and
  shows its lyrics. The user starts it, a notification shows while it runs, and it can
  be stopped from the notification or the quick settings tile."
- *Media playback*: "Plays songs from the user's library and the catalog, with lock
  screen and notification controls."

**Sensitive access** (explain in the listing and on the in-app screen that asks):

- *Notification access*: "Used only to see which song another music app is playing
  and its position, so Zema can show synced lyrics. Notification text is never read
  or sent."
- *Display over other apps*: "Shows floating synced lyrics over the music app the
  user is listening with. Turned on by the user."

## 7. Store listing

- App icon 512×512 (`apps/mobile/assets/icon/icon.png` scaled down)
- Feature graphic 1024×500
- 2–8 phone screenshots
- Short description (80 characters) and full description, in English and Amharic

## 8. Product requirements (from February 15, 2027)

- **DEX size:** Zema has 3.9 MB, below the 10 MB that triggers the rule. R8 is on for
  release builds.
- **Memory:** watch Android vitals after release. The heavy parts are clip making,
  album art and the image cache.
- **16 KB pages:** all native libraries are aligned (checked with
  `zipalign -c -P 16 -v 4 app-release.apk`).

## 9. YouTube

What Zema does, and the rule it follows (checked December 16, 2026):

| Rule | In Zema |
|---|---|
| Only YouTube's own player, 200×200 px or larger, nothing over it ([minimum functionality](https://developers.google.com/youtube/terms/required-minimum-functionality)) | The sync step and a song's video page show it above everything else; it is taken away while a dialog is open |
| No autoplay, no background play, no separate audio ([policy guide](https://developers.google.com/youtube/terms/developer-policies-guide)) | It starts when the user presses play (or Play video on a song's page) and pauses when Zema leaves the screen; there is no download |
| The app names itself in the Referer | `https://com.zemaapp.zema` |
| Link YouTube's terms and Google's privacy policy | Recording step, terms page, privacy page |
| YouTube data kept 30 days at most | Titles and thumbnails are deleted and looked up again |
| Disclosure before notification access ([User Data](https://support.google.com/googleplay/android-developer/answer/10144311)) | A dialog before Android's settings, with Not now |

Timing over the YouTube app only reads the position Android reports. It never controls
YouTube, and its window stays off the top third of the screen, where the video is.

**Before release:** deploy the privacy and terms pages. **Still open:** YouTube's
policies ask apps that embed videos to look up each video's "made for kids" status, which
needs a YouTube Data API key. Zema uses the privacy-enhanced player for every video
instead; confirm that this is enough, or add the lookup.
