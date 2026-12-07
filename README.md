# Belot Helper (`belot_score`)

A simple Flutter app that counts and stores scores for the card game Belot.

Play in sessions: each session holds one or more games, each game holds its
score entries. Enter the points for each hand as you play, watch the running
total update, fix mistakes by editing or deleting entries, and keep the whole
history stored on your device. Available in English and Bulgarian.

## Features

- Sessions with a full game history (rename, review, delete)
- Add score entries (our points / their points) per hand
- Running game total always visible at the top, with a session tally underneath
- Edit or delete individual entries (with confirmation)
- When a side reaches the target score (151) the app asks if the game is
  finished; finished games stay in the session's history
- Reset, finish, or start a new game/session (destructive actions confirm first)
- Everything persisted locally with [Hive](https://pub.dev/packages/hive) —
  survives app restarts; older single-game data is migrated automatically
- Settings: theme (auto / light / dark) and language (auto / English / Bulgarian)
- Localized UI: English and Bulgarian

## Getting started

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install)
(developed with Flutter 3.44 / Dart 3.12).

```sh
flutter pub get   # fetch dependencies
flutter run       # run on a connected device, emulator, or Chrome
```

## Development

| Task | Command |
| --- | --- |
| Run (web) | `flutter run -d chrome` |
| Tests | `flutter test` |
| Static analysis | `flutter analyze` |
| Hive codegen | `dart run build_runner build --delete-conflicting-outputs` |
| Localization codegen | `flutter gen-l10n` (runs automatically on build/run) |

### Code generation

- `lib/score.g.dart`, `lib/game.g.dart`, `lib/game_session.g.dart` (Hive
  `TypeAdapter`s) are generated from their models by `hive_generator` — re-run
  build_runner after changing a model. Never hand-edit them.
- `lib/l10n/app_localization*.dart` are generated from the `.arb` files and are
  gitignored. When adding strings, update **both** `app_en.arb` and
  `app_bg.arb`.

See [AGENTS.md](AGENTS.md) for architecture notes, conventions, and testing
pitfalls.

## Project structure

- `lib/main.dart` — app bootstrap (Hive init, legacy migration, providers, theme)
- `lib/gamesbloc.dart` — sessions, games and score entries state over Hive
- `lib/settings_bloc.dart` — theme and language preferences
- `lib/score.dart`, `lib/game.dart`, `lib/game_session.dart` — Hive models with
  generated adapters
- `lib/homepage.dart` — main screen: totals, entry list, FAB menu
- `lib/sessions_screen.dart` — session history list
- `lib/session_detail_screen.dart` — one session with its games and scores
- `lib/session_formatting.dart` — shared session label and date/time helpers
- `lib/settings_screen.dart` — theme and language settings
- `lib/rowscore.dart`, `lib/inputpointsdialog.dart`, `lib/confirmdialog.dart`,
  `lib/error_app.dart` — UI pieces
- `lib/l10n/` — localization sources (ARB)
- `test/` — widget tests (real Hive box in a temp dir) and migration tests

## Versioning

`MAJOR.MINOR.PATCH+BUILD` in `pubspec.yaml`; the build number maps to Android's
`versionCode` and must increase with every store upload. Git releases are
tagged `vMAJOR.MINOR.PATCH` (current: v2.0.0).

## License

Copyright 2026 Philip Bonev

Licensed under the Apache License, Version 2.0. See [LICENSE](LICENSE) for the
full text.
