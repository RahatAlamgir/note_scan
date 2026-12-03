# NoteScan – Progress Log

Newest entry on top, oldest at the bottom. Plan: `Doc/04-build-guide.md`.

---

## 2026-12-03 14:35 · Repo hygiene · Proper .gitignore
- Rewrote `.gitignore`: ignores `Doc/ScreenShot/` (CamScanner reference images), `.claude/`, IDE/OS files, build output, generated code (`*.g.dart`, `*.drift.dart`, `*.freezed.dart`; recreate with `dart run build_runner build`), secrets/signing files (keystores, `key.properties`, `local.properties`, `.env`), iOS/Android generated files and local `*.sqlite` files.
- `pubspec.lock` stays tracked (this is an app).
- Project is not a git repo yet; run `git init` when ready. Check `git status` before the first commit.

## 2026-12-03 14:27 · Phase 2 complete · Foundation built
- **2.1/2.2** core: `app_colors`, `app_spacing` (+ radius), `app_typography`, `app_strings`, `app_assets`, `app_constants`, `app_routes` (values from the design Tokens board, light + dark).
- **2.3** `app/app_theme.dart` (Material 3 light/dark), `note_scan_app.dart`, `main.dart` with ProviderScope.
- **2.4** `app/app_router.dart`: splash, 4-tab shell (go_router StatefulShellRoute), routes /scan /editor /crop /document/:id /export /viewer. 12 stub pages in `presentation/feature/*/view/` using the temporary `presentation/core/stub_page.dart` (delete in Phase 3).
- **2.5** `app/app_providers.dart` (placeholder wiring), `themeModeProvider` in `me/controller/settings_controller.dart`.
- **2.6** Replaced the default counter test with a smoke test (splash -> Home -> Files -> Me). `flutter analyze`: no issues. `flutter test`: passed. Not yet run on a physical device/emulator.
- README rewritten with structure and doc index.
- Next: Phase 3, step 3.1 (placeholder data).

## 2026-12-03 14:24 · Phase 1 complete · Packages installed, analyze clean
- **1.6** `flutter pub get` OK, `flutter analyze`: no issues.
- **1.5** Declared `assets/images/` and `assets/icons/` in `pubspec.yaml` (created with `.gitkeep`). `uses-material-design` was already on. gen_l10n is **deferred**: all text goes through `AppStrings` for now (English only); l10n can be added in Phase 6 without changing screens much.
- **1.4** `AndroidManifest.xml`: app label is now "NoteScan"; added `CAMERA` permission and optional camera feature. No storage permission needed (file_picker and image_picker use the system pickers). `minSdk` stays `flutter.minSdkVersion`; will re-check if a plugin complains at build time.
- **Flutter 3.50 note:** `package:flutter/material.dart` is deprecated. The app must import `package:material_ui/material_ui.dart`. Added `material_ui ^1.12.0` as a direct dependency and switched `lib/main.dart` and `test/widget_test.dart`. **All new code uses `material_ui`.**
- Open item (needs the user): Android toolchain is incomplete on this PC (cmdline-tools missing, licenses not accepted). Run `flutter doctor --android-licenses` and install cmdline-tools via Android Studio SDK Manager before building an APK. Does not block Phases 2–3 if we run on Windows/Chrome.

## 2026-12-03 14:23 · Step 1.3 · Dev packages added
- `drift_dev ^2.35.3`, `build_runner ^2.17.1`, `mocktail ^1.0.5`.

## 2026-12-03 14:22 · Step 1.2 · Runtime packages added (adjusted)
- Added: `flutter_riverpod ^3.5.0`, `go_router ^18.1.5`, `drift ^2.35.4`, `path_provider ^2.1.6`, `path ^1.9.1`, `cunning_document_scanner ^3.1.0`, `image ^4.13.1`, `pdf ^3.13.1`, `pdfrx ^3.2.0`, `share_plus ^13.3.1`, `file_picker ^13.4.1`, `image_picker ^1.2.4`, `permission_handler ^13.0.2`, `intl ^0.20.3`, `uuid ^4.6.0`.
- **Deviation from `02-project-structure.md`:** did **not** keep `sqlite3_flutter_libs`. The resolver gave only `0.6.0+eol` (end-of-life stub); Drift 2.35 with `sqlite3` 3.x bundles SQLite itself. Removed it. Update that doc line when convenient.

## 2026-12-03 14:21 · Step 1.1 · Environment checked
- Flutter 3.50.1 (stable), Windows 11. Doctor: Flutter, Windows, Chrome, VS Build Tools OK; Android toolchain has 2 issues (see 14:24 entry).

## 2026-12-03 14:20 · Planning · Build guide and log created
- Added `Doc/04-build-guide.md` (6 phases: packages → foundation → UI with placeholder data → domain/data → wiring → polish).
- Added this log.
- Decisions confirmed from the earlier docs: Riverpod, Drift + files, `cunning_document_scanner`.
- Earlier today: UI design canvas published (11 screens + dialogs + viewer), source in `Doc/design-artifact/project/`.


