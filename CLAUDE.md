# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

ClueMaster (package name `clue_master`, app title "MissionControl") is a Flutter app for building and
playing interactive scavenger hunts / rallies. It has two sides: a player UI (enter/scan codes, view
multimedia clues, solve riddles, GPS/geofence triggers, inventory) and a password-protected admin/editor
area for authoring hunts. The codebase and most comments are in German.

## Commands

```bash
flutter pub get                      # install dependencies
flutter run                          # run on a connected device/emulator
flutter analyze                      # static analysis / lint (flutter_lints, see analysis_options.yaml)
flutter test                         # run Dart tests
flutter test test/widget_test.dart   # run a single test file
flutter test --name "smoke test"     # run a single test by name
flutter build apk                    # Android build (also: ios, windows, macos, linux, web)
```

Note: `test/widget_test.dart` is the default placeholder (body commented out). `test/*.py` are standalone
developer utilities (line counting, project snapshots), not part of the test suite.

### Required `.env`

`main()` calls `dotenv.load(fileName: ".env")` before `runApp`, so a `.env` file at the repo root is
**required to start the app**. It is gitignored and declared as a Flutter asset in `pubspec.yaml`. The
Gemini API key for AI features is read from here (`lib/core/constants.dart` is a legacy/empty fallback).

## Architecture

Layered structure under `lib/`:

- **`core/`** — cross-cutting services and theming. Services are plain Dart classes (often singletons),
  e.g. `auth_service.dart` (admin session, valid 60 min), `ai_service.dart` + `ai_prompt_library.dart`
  (Gemini text/image generation via `google_generative_ai`), `api_service.dart` (uploads/downloads hunts
  to a remote Synology server for sharing), `import_export_service.dart` (zip-based `.cluemaster` bundles
  via `archive`), `code_generator_service.dart`, `sound_service.dart`.
- **`data/models/`** — plain data classes with `fromJson`/`toJson`. The aggregate root is **`Hunt`**, which
  owns `Map<String, Clue> clues`, `Map<String, Item> items`, `List<GeofenceTrigger> geofenceTriggers`, and
  `clueOrder`. A `Clue` (a "station") carries a type/content, optional riddle, `nextClueCode` links, and
  `ItemInteraction` rules. Clues reference each other by `code`, so renaming a clue must update referrers.
- **`data/repositories/`** — persistence. `HuntRepository` reads/writes JSON files in the app documents
  directory (`hunts.json`, `working_copies.json`, `ongoing_progress.json`, `progress_history.json`) and
  seeds defaults from `assets/*.json` on first run. `defaultGlobalItems` (the built-in item library) is
  defined here. `settings_repository.dart` stores the admin password (default `admin123`).
- **`features/`** — UI grouped by feature: `home/`, `clue/` (player clue/riddle/GPS screens),
  `admin/` (editor, AI generator, geofence/item managers, mission control), `dashboard/`, `inventory/`,
  `notebook/`, `shared/` (reusable widgets, QR scanner, media widgets, interactive widgets like
  caesar cipher / flashlight / mosaic).

### State management

Uses the `provider` package with `ChangeNotifier`. Global providers registered in `main.dart`:
`ThemeProvider`, `HuntProvider`, `DesktopEditorProvider`. `ActiveHuntProvider` tracks the in-progress
play session (active hunt, unlocked clue codes, collected items, progress saving).

### Editor & command/undo system

There are two authoring experiences: a mobile editor (`admin/admin_editor_screen.dart`) and a desktop
editor (`admin/desktop_editor_screen.dart` with `DesktopEditorProvider`). Edits go through a command
pattern: `HuntProvider` dispatches `Command` objects (`admin/state/commands.dart`) to a `CommandHistory`
(`admin/state/command_history.dart`) that powers undo/redo. Prefer routing mutations through commands so
history stays consistent, rather than mutating `hunt.clues` directly.

## Conventions

- Always use a colon in Dart imports (`import 'dart:io';`, `import 'package:...';`) — see `gemini.md`.
- Hunts/clues/items are linked by string codes/ids; when removing or renaming, update all references
  (`nextClueCode`, item interactions, geofence rewards) and `clueOrder`.
- New persisted fields need handling in both `fromJson` and `toJson` (and usually a sensible default).
