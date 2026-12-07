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

- `lib/main.dart` — bootstrap: initializes Hive, registers the adapters, opens
  the legacy score box, the session box and the settings box, migrates old
  scores, wraps the app in `MultiProvider` (`GamesBloc`, `SettingsBloc`), picks
  light/dark theme. Startup failures render `ErrorApp`.
- `lib/gamesbloc.dart` — `GamesBloc` (`ChangeNotifier`): sessions, games and
  score entries over a Hive box. Owns the `scoreBoxName`/`sessionBoxName`
  constants, `gameTargetScore` (151) and `migrateLegacyScores`. Accepts an
  injected `Box<GameSession>` (`GamesBloc(sessionBox: ...)`) so tests can
  isolate state.
- `lib/score.dart` — `Score` model (immutable `left`/`right` ints) with a
  generated Hive `TypeAdapter` in `lib/score.g.dart`.
- `lib/game.dart` — `Game` model: one played game — score entries plus start
  and finish time (Hive `typeId: 3`, generated `lib/game.g.dart`).
- `lib/game_session.dart` — `GameSession` model: sequential id, creation time,
  optional user name, played games (Hive `typeId: 2`, generated
  `lib/game_session.g.dart`).
- `lib/homepage.dart` — main screen: current game total in the AppBar with the
  session label/tally underneath, list of entries, animated FAB menu (add /
  reset / finish game / new session / settings — only the settings item when
  no game is in progress). Shows the session summary once the game is finished
  and a welcome screen when no session exists.
- `lib/sessions_screen.dart` — session history: list (newest first), start a
  new session, delete a session, reset all data.
- `lib/session_detail_screen.dart` — one session: totals, every game with its
  scores, rename/delete the session, start the next game.
- `lib/session_formatting.dart` — shared session label and date/time helpers.
- `lib/settings_bloc.dart` — `SettingsBloc` (`ChangeNotifier`): theme and
  language choice, persisted as plain strings in `settingsBoxName`. Accepts an
  injected `Box` (`SettingsBloc(settingsBox: ...)`) so tests can isolate state.
- `lib/settings_screen.dart` — theme (auto/dark/light) and language
  (auto/English/Bulgarian) choices; "auto" follows the device settings.
- `lib/rowscore.dart` — one score row with edit/delete actions.
- `lib/inputpointsdialog.dart` — dialog for entering a score pair (validated).
- `lib/confirmdialog.dart` — generic yes/no confirmation (custom button labels
  optional) for destructive actions.
- `lib/error_app.dart` — startup error screen.
- `lib/l10n/` — ARB sources (`app_en.arb`, `app_bg.arb`) and generated
  localization code.

State management is plain `provider` + `ChangeNotifier`. Persistence is Hive: a
`sessionBox` of `GameSession`, each holding its `Game`s and their `Score`
entries, plus a `settingsBox` with the user's theme/language preferences. Do
not introduce additional state or storage libraries without a strong reason.

The app is played in sessions: a session holds one or more games, a game holds
score entries. When a side reaches `gameTargetScore` (151) the user is asked
whether the game is finished; finishing a game keeps it in the session history
and the next game is started manually. Older versions stored a single game's
scores in `scoreBox`; `migrateLegacyScores` moves that data into session 1 on
first start.

## Code generation

- `lib/score.g.dart`, `lib/game.g.dart` and `lib/game_session.g.dart` are
  generated from their models by `hive_generator` (build_runner). Never
  hand-edit them; regenerate instead. (This actually happened once: pasted
  imports turned `score.g.dart` into invalid Dart.)
- `lib/l10n/app_localization*.dart` are generated from the `.arb` files and are
  **gitignored** — they appear on every `flutter run`/`flutter build`.
- New user-facing strings must be added to **both** `app_en.arb` and
  `app_bg.arb`, then regenerated.

## Communication

The project owner writes in Bulgarian. Everything about the code (change
summaries, explanations, status, questions) must be written **first in English,
then in Bulgarian**, in that order. Code, comments, commit messages, and
user-facing strings stay in English unless they are localized strings.

Собственикът на проекта пише на български. Всичко, свързано с кода (обобщения
на промени, обяснения, статус, въпроси), се пише **първо на английски, след това
на български**, в този ред. Кодът, коментарите, съобщенията за комити и
текстовете в приложението остават на английски, освен локализираните низове.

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
- **Keep [README.md](README.md) in sync with the project.** Any change to
  features, commands, project structure, code generation, or versioning must be
  reflected in the README in the same change — update the relevant section(s)
  as part of the work, not as an afterthought.

## Testing

`test/widget_test.dart` holds widget tests that run against a real Hive box in
a temp directory; `test/migration_test.dart` covers the legacy score migration
with plain unit tests. Hard-won pitfalls — follow them or the suite will hang:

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
- A fresh box has no session yet: widget tests must tap "Start a session" on
  the welcome screen first. FAB menu items ("Add", "New session", ...) only
  become tappable after opening the menu with `find.byType(AnimatedIcon)`.

## Versioning

The app version lives in `pubspec.yaml` (`version: MAJOR.MINOR.PATCH+BUILD`):

- `MAJOR.MINOR.PATCH` is semantic versioning: patch for bug fixes, minor for
  new features, major for breaking changes/rewrites.
- `+BUILD` (after the plus) is the build number. It maps to Android's
  `versionCode` and iOS's build number and **must increase with every store
  upload** — bump it whenever you bump the version.
- Tag releases in git as `vMAJOR.MINOR.PATCH` (e.g. `v1.1.0`).

## Known limitations

- Session numbers are derived from the highest existing id, so deleting the
  newest session makes its number available for the next one.
- Sessions live only on the device; there is no export/backup yet.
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
