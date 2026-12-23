# Zema

Music player and synchronized-lyrics companion for Ethiopian Orthodox Tewahedo mezmur.
Plays local files, detects songs playing in YouTube / Telegram, and shows synced lyrics
in a floating window. Community-contributed lyrics with moderation; Google sign-in for
contributing and backup/restore.

## Repository layout

```
apps/
  mobile/            Flutter app (Android/iOS); native Kotlin in android/app/src/main/kotlin
  admin/             admin website for moderators (Flutter web, docs/admin-website.md)
packages/
  zema_core/         shared pure-Dart domain logic: models, lyrics, search, matching,
                     repository interfaces
  zema_data/         the Supabase implementations of zema_core's repositories
backend/             Supabase: schema, access rules, functions, tests, seed data
docs/                roadmap.md (specsmd start), screens.md, design-system.md,
                     flutter-build-notes.md
design/              screen images (design/screens/) and design canvas source
pubspec.yaml         Dart pub workspace root (single shared lockfile)
```

## Getting started

```
flutter pub get          # from the repo root; resolves all workspace members
cd apps/mobile && flutter run
```

Online lyrics and sign-in need a backend: see [backend/README.md](backend/README.md).

## Tests

```
cd apps/mobile && flutter test                                  # the app
cd apps/mobile/android && ./gradlew :app:testDebugUnitTest      # its Kotlin code
cd apps/admin && flutter test
cd packages/zema_core && dart test
cd packages/zema_data && dart test                              # some need the local backend
cd backend && npx supabase test db
```

Gradle needs `JAVA_HOME`; Android Studio's Java works.

## Reference

The earlier Kotlin app, [LyricFlow](https://github.com/GutemaG/LyricFlow), is used as a
reference only.
