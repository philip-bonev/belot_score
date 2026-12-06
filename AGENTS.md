# AGENTS.md

Guidance for AI coding agents (and humans) working in this repository.

## Project

**Belot Helper** (`belot_score`) — a small Flutter app that counts and stores
scores for the card game Belot. Points are entered per hand, a running total is
shown, and the history is persisted locally with Hive. The UI is localized in
English (`en`) and Bulgarian (`bg`), and follows the system light/dark theme.

## Commands

| Task | Command |
| --- | --- |
| Fetch dependencies | `flutter pub get` |
| Run (web) | `flutter run -d chrome` |
| Run (device/emulator) | `flutter run` |
| Tests | `flutter test` |
| Static analysis | `flutter analyze` — must stay at *No issues found* |
| Hive codegen | `dart run build_runner build --delete-conflicting-outputs` |
| Localization codegen | `flutter gen-l10n` (also runs automatically on `flutter run`/`flutter build`) |

## Architecture

- `lib/main.dart` — bootstrap: initializes Hive, opens the score box, wraps the
  app in `ChangeNotifierProvider<GamesBloc>`, picks light/dark theme. Startup
  failures render `ErrorApp`.
- `lib/gamesbloc.dart` — `GamesBloc` (`ChangeNotifier`): score entries and the
  running total over a Hive box. Owns the `scoreBoxName` constant. Accepts an
  injected `Box<Score>` (`GamesBloc(scoreBox: ...)`) so tests can isolate state.
- `lib/score.dart` — `Score` model (immutable `left`/`right` ints) with a
  generated Hive `TypeAdapter` in `lib/score.g.dart`.
- `lib/homepage.dart` — main screen: overall score in the AppBar, list of
  entries, animated FAB menu (add / reset / finish game).
- `lib/rowscore.dart` — one score row with edit/delete actions.
- `lib/inputpointsdialog.dart` — dialog for entering a score pair (validated).
- `lib/confirmdialog.dart` — generic yes/no confirmation for destructive actions.
- `lib/error_app.dart` — startup error screen.
- `lib/l10n/` — ARB sources (`app_en.arb`, `app_bg.arb`) and generated
  localization code.

State management is plain `provider` + `ChangeNotifier`. Persistence is a single
Hive box (`scoreBox`). Do not introduce additional state or storage libraries
without a strong reason.

## Code generation

- `lib/score.g.dart` is generated from `lib/score.dart` by `hive_generator`
  (build_runner). Never hand-edit it; regenerate instead. (This actually
  happened once: pasted imports turned it into invalid Dart.)
- `lib/l10n/app_localization*.dart` are generated from the `.arb` files and are
  **gitignored** — they appear on every `flutter run`/`flutter build`.
- New user-facing strings must be added to **both** `app_en.arb` and
  `app_bg.arb`, then regenerated.

## Conventions

- Every hand-written `.dart` file starts with the SPDX license header (not
  needed in generated files):
  ```dart
  // Copyright 2026 Philip Bonev
  // SPDX-License-Identifier: Apache-2.0
  ```
- File names are `lower_case_with_underscores`. The lint set is
  `package:flutter_lints/flutter.yaml` plus `avoid_print` and
  `prefer_single_quotes` (see `analysis_options.yaml`). Keep `flutter analyze`
  clean; CI-quality bar is zero issues.
- All user-facing strings go through `AppLocalizations` (both locales).
- Destructive actions (delete entry / reset game / finish game) must ask for
  confirmation via `createConfirmDialog`.
- Capture `ScaffoldMessenger` **before** awaiting; never use a `BuildContext`
  across an async gap without a `mounted`/`ctx.mounted` guard.
- Hive schema compatibility: `Score` uses `typeId: 1`, `left` = field 1,
  `right` = field 2. **Never change the typeId or existing field numbers** —
  already-stored boxes would fail to load. Add new fields with new numbers only.

## Testing

`test/widget_test.dart` holds widget tests that run against a real Hive box in
a temp directory. Hard-won pitfalls — follow them or the suite will hang:

- Hive file I/O never completes inside a widget test's fake-async zone. After
  any UI-triggered write/delete, let real time pass with `tester.runAsync(...)`
  interleaved with fake `pump`s (see `flushHiveIo` in the test file).
- Hive futures created in a test's fake-async zone **stall after that test
  ends**: any later Hive operation (a fresh test's `clear()`, `Hive.close()`)
  queues behind them forever. Therefore: one fresh box per test, injected via
  `GamesBloc(scoreBox:)`, and never chain Hive operations across tests.
- Do not `pumpAndSettle()` while a save is pending — the loading spinner
  animates forever. Use bounded `pump(duration)` calls.
- Guard `Hive.close()` in `tearDownAll` with `.timeout(...)`.

## Versioning

The app version lives in `pubspec.yaml` (`version: MAJOR.MINOR.PATCH+BUILD`):

- `MAJOR.MINOR.PATCH` is semantic versioning: patch for bug fixes, minor for
  new features, major for breaking changes/rewrites.
- `+BUILD` (after the plus) is the build number. It maps to Android's
  `versionCode` and iOS's build number and **must increase with every store
  upload** — bump it whenever you bump the version.
- Tag releases in git as `vMAJOR.MINOR.PATCH` (e.g. `v1.1.0`).

## Known limitations

- "Finish game" currently clears all scores (same as reset); archiving finished
  games is a planned feature.
- Upstream Hive is in maintenance mode; a migration to the maintained fork
  (`hive_ce`) may be warranted eventually. The `hive_generator` analyzer
  version warning during builds is harmless.

## License

Copyright 2026 Philip Bonev

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.

The full license text is in [LICENSE](LICENSE).
