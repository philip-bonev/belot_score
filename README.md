# Belot Helper (`belot_score`)

A simple Flutter app that counts and stores scores for the card game Belot.

Enter the points for each hand as you play, watch the running total update,
fix mistakes by editing or deleting entries, and keep the whole game history
stored on your device. Available in English and Bulgarian.

## Features

- Add score entries (our points / their points) per hand
- Running overall score always visible at the top
- Edit or delete individual entries (with confirmation)
- Reset or finish a game (with confirmation)
- Scores persisted locally with [Hive](https://pub.dev/packages/hive) —
  survive app restarts
- Light and dark theme (follows the system setting)
- Localized: English and Bulgarian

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

- `lib/score.g.dart` (Hive `TypeAdapter`) is generated from `lib/score.dart` by
  `hive_generator` — re-run build_runner after changing the model.
- `lib/l10n/app_localization*.dart` are generated from the `.arb` files and are
  gitignored. When adding strings, update **both** `app_en.arb` and
  `app_bg.arb`.

See [AGENTS.md](AGENTS.md) for architecture notes, conventions, and testing
pitfalls.

## Project structure

- `lib/main.dart` — app bootstrap (Hive init, provider setup, theme)
- `lib/gamesbloc.dart` — score state (entries + totals) over a Hive box
- `lib/score.dart` — score model with generated Hive adapter
- `lib/homepage.dart` — main screen: totals, entry list, FAB menu
- `lib/rowscore.dart`, `lib/inputpointsdialog.dart`, `lib/confirmdialog.dart` —
  UI pieces
- `lib/l10n/` — localization sources (ARB)

## License

Copyright 2026 Philip Bonev

Licensed under the Apache License, Version 2.0. See [LICENSE](LICENSE) for the
full text.
