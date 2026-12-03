# NoteScan – Step-by-Step Build Guide

This is the working checklist. Claude follows it top to bottom, ticks each box when the step is done, and writes every change to `Doc/05-progress-log.md` (newest entry on top, with a timestamp).

**Source of truth (do not contradict):**
- `Doc/01-system-design.md` – scope, architecture, packages, flows
- `Doc/02-project-structure.md` – folders, naming, dependency rules
- `Doc/03-ui-design-plan.md` – palette, screens
- Design canvas: https://claude.ai/artifact/KHQvqpfjpthAenpB7mo2VJ (source in `Doc/design-artifact/project/`)
- Reference screenshots: `Doc/ScreenShot/CamScanner SS/` (layout ideas only, no CamScanner branding)

**Decisions already made:** Flutter, Android first, Riverpod, go_router, Drift (SQLite) + files, `cunning_document_scanner` for scanning, offline-first, no ads/accounts/AI in v1.

## Working rules

1. **Order:** (1) install all packages → (2) foundation → (3) UI for every feature with placeholder data → (4) everything else (data, logic, wiring).
2. **Many small files, one job each.** No file holds a whole feature. Follow `02-project-structure.md` exactly (`presentation/feature/<name>/view|controller|widgets`, shared widgets in `presentation/core/`).
3. **No hard-coded values in widgets:** text in `AppStrings`, colors in `AppColors`, spacing/radius in `AppSpacing`, assets in `AppAssets`.
4. Every class gets a short `///` doc comment.
5. After each step run `flutter analyze` (must be clean) and, once the app runs, check it builds.
6. After each step: tick the box here **and** add a log entry (see "Progress log rules").
7. **Ask the user** (don't guess) when: a choice changes the product, a package is unavailable or conflicts, a design detail is missing, or something would be deleted or overwritten.
8. Don't commit/push unless the user asks. Keep `README.md` updated when structure changes.
9. Phase 3 screens use **placeholder data only** (a `placeholder_data.dart` per feature or in `core/`). No database, camera or file access yet.

## Progress log rules (`Doc/05-progress-log.md`)

- Newest entry on **top**, oldest at the bottom.
- Entry format:
  ```
  ## 2026-12-03 14:35 · Step 1.2 · short title
  - What changed (files added/edited)
  - Result (analyze/build status)
  - Notes / questions
  ```
- One entry per finished step (or per notable fix). Use the machine's local time.

---

## Phase 1 – Install all packages

- [x] **1.1** Check the environment: `flutter --version`, `flutter doctor`, note anything broken.
- [x] **1.2** Add runtime packages with `flutter pub add`: `flutter_riverpod`, `go_router`, `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, `cunning_document_scanner`, `image`, `pdf`, `pdfrx`, `share_plus`, `file_picker`, `image_picker`, `permission_handler`, `intl`, `uuid`.
- [x] **1.3** Add dev packages: `drift_dev`, `build_runner`, `mocktail`.
- [x] **1.4** Android setup: `minSdk` (scanner/pdfrx need it), camera + storage permissions in `AndroidManifest.xml`, app label "NoteScan", check Gradle builds.
- [x] **1.5** Enable `uses-material-design`, `flutter_gen` l10n config, declare `assets/` folders in `pubspec.yaml`.
- [x] **1.6** `flutter pub get` + `flutter analyze` clean. Log the final package versions.

## Phase 2 – Foundation

- [x] **2.1** Create the folder skeleton from `02-project-structure.md` (empty folders get a placeholder file only if needed).
- [x] **2.2** `core/`: `app_colors`, `app_typography`, `app_spacing`, `app_strings`, `app_assets`, `app_constants`, `app_routes` (values from the design canvas Tokens board, light + dark).
- [x] **2.3** `app/app_theme.dart` (Material 3 light + dark), `note_scan_app.dart`, `main.dart` with `ProviderScope`.
- [x] **2.4** `app/app_router.dart` with go_router: splash, bottom-nav shell (Home/Files/Tools/Me), full-screen routes `/scan`, `/editor`, `/crop`, `/document/:id`, `/export`, `/viewer`. Pages can be empty stubs.
- [x] **2.5** `app/app_providers.dart` (empty wiring, ready for Phase 4). Theme mode provider.
- [x] **2.6** Run the app, confirm it opens with the theme and the 4 tabs navigate.

## Phase 3 – UI for every feature (placeholder data)

Match the design canvas screen by screen. Build shared widgets first, then features in this order.

- [x] **3.1** Placeholder data: sample documents, folders, pages, tools (use the same names as the design: "Math Notes 03-12-2026", "Bank Receipt", ...).
- [x] **3.2** Shared widgets in `presentation/core/`: `app_button`, `app_search_bar`, `app_bottom_nav_bar`, `bottom_action_bar`, `document_tile`, `document_grid_card`, `page_thumbnail`, `section_header`, `empty_state`, `loading_view`, `error_view`, `confirm_dialog`.
- [x] **3.3** `splash` (S01)
- [x] **3.4** `main` shell with bottom nav (S02–S05 container)
- [x] **3.5** `home` (S02): search, 4 quick actions (Extract Text = disabled "Soon"), recents, camera FAB
- [x] **3.6** `files` (S03): action tiles, folders, All (n), sort, grid/list toggle, select mode
- [x] **3.7** `tools` (S04): Scan / Import / Convert groups
- [x] **3.8** `me` (S05): theme selector (working), page size, quality, storage, about
- [x] **3.9** `scan` (S06): camera-style screen with permission explainer (S13) – placeholder preview
- [x] **3.10** `editor` (S07 + S08 crop): page preview, pager, filter strip (working preview filters), toolbar, crop handles
- [x] **3.11** `document` (S09): title edit, 2-column page grid, bottom actions
- [x] **3.12** `export` (S10): format segmented control, quality slider, page size, range, Save/Share
- [x] **3.13** `viewer` (S11): placeholder pages, page pill, thumbnail strip
- [x] **3.14** Dialogs/sheets (S12): rename, delete confirm, move to folder, sort options
- [x] **3.15** Empty/error states (S13) wired to each list
- [x] **3.16** Dark mode check on every screen; fix contrast and overflow; test at 360 and 412 widths
- [x] **3.17** Review with the user. **Stop and ask for sign-off before Phase 4.**

## Phase 4 – Domain and data

- [x] **4.1** `domain/enums`: `page_filter`, `export_format`, `sort_option`
- [x] **4.2** `domain/entities`: `document`, `scan_page`, `folder`, `export_options`
- [x] **4.3** `core/errors/failures.dart`, `core/utils/result.dart`
- [x] **4.4** `domain/repositories` and `domain/services` (interfaces only)
- [x] **4.5** Drift database: tables (`documents`, `pages`, `folders`, `tags`, `document_tags`), DAOs, run `build_runner`
- [x] **4.6** `data/models` mappers, `data/storage/file_storage.dart` (scans folder layout from the system design)
- [x] **4.7** Repository implementations (`document`, `folder`, `settings`)
- [x] **4.8** Services: scanner (`cunning_document_scanner`), image processor (`image` in an isolate), PDF builder (`pdf`), share (`share_plus`)
- [x] **4.9** Use cases (one small class each, `call()`): scan, documents, folders, editing, export
- [x] **4.10** Register everything in `app/app_providers.dart`
- [x] **4.11** Unit tests for use cases and repositories (fake data sources with `mocktail`)

## Phase 5 – Wire features to real data

- [x] **5.1** Settings persisted (theme, quality, page size, sort, view mode)
- [x] **5.2** Home recents + Files list/folders/search/sort/grid-list/multi-select from the database
- [x] **5.3** Scan flow: lazy camera permission → scanner → editor → Save (copy files, thumbnails, DB rows)
- [x] **5.4** Editor: real crop, rotate, filters (non-destructive: original + edit params)
- [x] **5.5** Document screen: rename, reorder, delete page, add page, delete document, move to folder
- [x] **5.6** Import images (gallery) and import PDFs (storage)
- [x] **5.7** Export PDF/PNG/JPG with quality and page size; share sheet
- [x] **5.8** PDF viewer with `pdfrx` (open any PDF, optional "Save to my documents")
- [x] **5.9** Tools tab actions (Images to PDF, PDF to Images, Compress PDF if feasible; others stay "Soon") (done via editor + export; Compress PDF, To Word, Extract Text, Timestamp, Signature stay "Soon")

## Phase 6 – Polish and release readiness

- [x] **6.1** Error handling: snackbars with retry, "denied forever" permission path (message with Settings steps + gallery fallback; real-phone check pending)
- [x] **6.2** Performance: thumbnails in lists, downscaled previews, isolates for heavy work
- [x] **6.3** Widget tests for key screens, one integration test (scan → save → export)
- [x] **6.4** App icon, launch screen, app name
- [x] **6.5** `README.md` final: structure, how to run, how to test
- [x] **6.7** Release permissions, signing, Play Store setup: done, see `Doc/06-release.md` (upload key still to be created by you)
- [x] **6.6** Final `flutter analyze`, `flutter test`, `flutter build apk --release`

## Later (not in v1)

OCR / Extract Text, ID card mode, signature, PDF merge/split/password, cloud sync, collage, Bangla localization.




