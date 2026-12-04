# NoteScan – Progress Log

Newest entry on top, oldest at the bottom. Plan: `Doc/04-build-guide.md`.

---

## 2026-12-04 19:00 - PowerPoint (.pptx) read support

- New `lib/data/pptx/` (own reader, no converter, offline), same idea as Word: Import Files / "Open with" accept `.pptx`; each slide is drawn as a PNG, saved as a document and opened in the viewer (reader, not editor). Export / Share / filters work like any document.
- Reader: slide size, visible slides only (hidden ones skipped), slide -> layout -> master inheritance (placeholder position, text style, colours via the master's colour map), master / layout decoration drawn under the slide's own shapes, groups (scaled), pictures (crop, ellipse / rounded masks), tables (table styles from `tableStyles.xml`, banded-row look when a built-in style is only named), connectors.
- Drawing: preset shapes (rect, rounded rect, ellipse, triangle, diamond, arrows, star, hexagon ...) and free-form paths, solid / gradient / picture fills, dashed outlines, rotation and flips, bullets and numbered lists, line / paragraph spacing, shrink-text-on-overflow, slide-number fields. Text reuses the Word layout engine and the bundled Carlito / Tinos / Arimo / Cousine fonts.
- Charts / diagrams / media are shown as a grey "not shown" box. Not drawn: shadows and other effects, WordArt, vertical text, SmartArt, EMF / WMF pictures, old `.ppt` files. Aptos is drawn with Carlito.
- Android: `.pptx` added to the "Open with" / "Share to" filters and to the file copy in `MainActivity.kt`.
- Tests: `test/data/pptx/pptx_reader_test.dart` (sample built by `scripts/make_sample_pptx.py`), `import_file_test.dart` extended.

## 2026-12-04 17:30 - Scan-style loading indicator

- The busy box now uses `ScanLoader` (`presentation/core/scan_loader.dart`) instead of a plain spinner: the NoteScan icon (amber tile, white page with folded corner, scanner corners) drawn in code. A light beam sweeps down the page and the grey text lines turn dark as it passes; the corner brackets breathe slowly. Colours come from `AppColors`, so it follows the brand.

## 2026-12-04 17:00 - Loading box with Cancel while a file opens

- Opening a PDF / Word file (Import Files or "Open with") now shows a centred box with a spinner, "Opening file..." and a Cancel button over a dimmed screen. Everything underneath ignores touches; the Back button cancels too.
- Cancel really stops the work: `CancelToken` is checked between pages by the Word renderer and the PDF page renderer, which delete the pages they already made. Reading the Word file itself (a short first step) cannot be interrupted, but its result is dropped.
- New: `core/utils/cancel_token.dart`, `presentation/core/busy_controller.dart` + `busy_overlay.dart` (reusable for other long jobs), `ImportFile.pick()` / `fromPath(cancel:)`. Test: `test/presentation/busy_overlay_test.dart`.

## 2026-12-04 16:30 - Fix: "Page Not Found" when opening a file from Email

- Cause: Flutter used the file's address (`content://...`) as the screen to show, and the router has no such screen.
- Fix: `MainActivity.shouldHandleDeeplinking() = false` (the file is handled only by our own channel) and a router redirect that ignores `content://` / `file://` addresses. Kotlin compiles, analyze clean. Needs a rebuild to check on the phone.

## 2026-12-04 16:00 - "Open with" for PDF and Word files

- NoteScan now shows up when a `.pdf` or `.docx` is opened from Email, Files, WhatsApp ... ("Open with") or shared to the app ("Share to").
- `AndroidManifest.xml`: intent filters (VIEW + SEND) for `application/pdf` and the Word mime type, plus file-name filters (`*.docx`, `*.pdf`) for apps that send a generic type.
- `MainActivity.kt`: copies the shared file (a temporary `content://` link) into `cache/incoming/<time>/<name>` and sends the path to Flutter over the `notescan/incoming` channel (works when the app is closed and when it is already open).
- Flutter: `IncomingFileService` (+ impl), `app/incoming_file_listener.dart` waits for the splash, then `ImportActions.openIncoming`: a PDF opens in the viewer, a Word file is drawn, saved as a document and opened in the viewer. `ImportFile.fromPath` added. Kotlin compiles; all 108 tests pass. Needs a rebuild and a real phone to try (cannot be tested on this PC).

## 2026-12-04 15:00 - Word files: shapes, and open as a reader

- Tested with the user's own CV (.docx from Google Docs): everything matched except the blue section headings ("Career Objective", "Education" ...), which are rounded-rectangle text boxes. Added shape support: rectangle / rounded box / ellipse / line, fill and outline colours (theme colours with lighter/darker adjustments), text inside (any paragraphs or tables), positioned from page / margin / paragraph. After the fix the two pages of the CV look like the original layout.
- Opening a Word file no longer goes to the editor/filter screen: it is saved as a document (named after the file) and opened in the PDF viewer (read, zoom, pages strip, share). A new tune button in the viewer's top bar opens the document screen (filters, pages, export). PDF imports still go to the editor.
- `ImportFile` now returns `ImportedFile(pages, name, openAsReader)`.
- Tests: shape reading test, updated import tests. Analyze clean.

## 2026-12-04 14:00 - Word (.docx) files: read, show like Word, export to PDF

- Import Files (Files tab, Tools tab) now accepts `.docx` as well as PDF. The Word file is read and drawn page by page; the pages become a normal document (editor, filters, PDF export, share).
- Own reader + layout engine in `lib/data/docx/` (no converter, offline): styles and style inheritance, theme fonts/colours, bold/italic/underline/colour/highlight/sub-superscript/caps, alignment incl. justify, indents, hanging lists with real bullets/numbers, tab stops with dot leaders, line spacing (multiple / exact / at least), space before/after (largest of the two), paragraph borders and shading, tables (widths, merged cells, shading, borders, table-style banding, repeated header rows), pictures (inline and behind-text), headers/footers with PAGE / NUMPAGES, several sections (landscape too), page breaks, widow/orphan and keep-with-next rules.
- Same look as Word: bundled look-alike fonts with identical letter widths (Carlito = Calibri, Tinos = Times New Roman, Arimo = Arial, Cousine = Courier New; SIL OFL, downloaded from github.com/google/fonts, about 7 MB). Line spacing uses the fonts' own line height, which equals Word's.
- Pages are drawn with Flutter's canvas to PNG (2000 px long side), so the PDF made from them looks exactly like the viewer (text in that PDF is not selectable).
- Renamed `ImportPdf` -> `ImportFile`, `ImportService.pickPdf` -> `pickDocument` (PDF + docx), `importPdf` action -> `importFile`.
- Not drawn yet (listed in `Doc/02-project-structure.md`): text boxes/shapes, charts, equations, footnotes, columns, text wrap around pictures, EMF/WMF, `.doc`, Aptos (drawn as Carlito).
- Tests: `test/data/docx/` (reader, page rendering of two generated sample files), `test/domain/usecases/import_file_test.dart`. Sample builder: `scripts/make_sample_docx.py`. I could not compare against real Word here (no Word on this PC), so the check was by eye on generated samples: give me a real .docx and I will compare.

## 2026-12-04 12:00 - "Me" is now "Settings" everywhere

- Bottom tab label is "Settings" with a gear icon (was "Me" with a person icon); the page title is "Settings".
- Code names: `AppRoutes.me` -> `AppRoutes.settings` (`/settings`), `AppStrings.tabMe` -> `tabSettings`, `meTitle` -> `settingsTitle`; tests renamed to match. Analyze clean, 94 tests pass.

## 2026-12-04 11:30 - Renamed feature folder me -> settings

- `feature/me/` is now `feature/settings/` and `me_page.dart` / `MePage` is `settings_page.dart` / `SettingsPage` (the folder holds settings, not a profile; the app has no accounts). The bottom tab is still labelled "Me" as in the design, and the route name is unchanged.
- Imports, tests and `Doc/02-project-structure.md` updated. Analyze clean, 94 tests pass.

## 2026-12-04 11:00 - Stronger filters

- User asked for a stronger effect. At full strength: Lighten gain 1.6 / +110, Enhance gain 3.2, B&W gain 7 (almost pure black on white), No shadow lifts up to 3.5x with more contrast. Same numbers in the preview and the saved page.
- B&W = black and white (grey scan with white paper and black ink, like a photocopy).

## 2026-12-04 10:00 - Filter strength slider (remembered, with reset)

- Problem: Lighten / Enhance / No shadow had almost no visible effect.
- Filters are now much stronger at the default (60%) and every filter has a **Strength slider** (0-100%) under the filter strip in the editor. The preview follows the slider live; the saved page uses the same strength.
- The last strength used for each filter is remembered (saved in settings as `filter_amount_<filter>`), and picking that filter again starts there. A **reset** button next to the slider puts it back to 60% (disabled when already 60%). The slider is hidden for Original.
- Each page stores its own `filterAmount` (database v2, upgrade adds the column automatically).
- No shadow: the saved result now evens out the lighting using a blurred background map (true shadow removal); the on-screen preview is only an approximation of it.
- Code: `ImageOps.applyFilter`, `AppSettings.filterAmounts`, `FilterAmountRow`, `EditorController.setFilterAmount/commit/reset`, `PageFilterStyle.previewFilter(amount)`.
- Tests: new `test/data/services/filter_amount_test.dart`; 94 tests pass, analyze clean.

## 2026-12-03 29:00 - Faster live outline (four changes)

- Measured first: one search took 70-130 ms on a PC, and the camera quality was not the cost. (The camera plugin uses one quality setting for preview, frames and photo, so "low quality while scanning, high quality for the photo" is not possible without native camera code.)
- 1. Smaller search picture: live frames are searched at 300 px (was 360); every pixel setting in `QuadFinder` now scales with the picture size. Tested down to 285 px: below about 300 the spiral rings are lost, so 300 is the floor. The full photo is still searched again after the shutter.
- 2. Cheaper search: candidates get a quick score (edge support x size) and only the best 14 get the expensive inside check (also sampled every 2nd pixel). About 2x faster on its own.
- 3. Smooth outline: `QuadOverlay` slides the corners to each new result (time constant 70 ms) instead of jumping.
- 4. `data/services/quad_worker.dart`: one long-lived isolate reused for every frame (frame bytes handed over with `TransferableTypedData`); before, a new isolate was started per frame.
- On the saved frames the search now takes about 12 ms (was about 100 ms) and all results match. New tests: the 300 px picture and the reusable worker. 90 tests pass, analyze clean. Not timed on the phone yet.

---

## 2026-12-03 28:00 - Spiral notebooks: right page only; search every 150 ms

- A spiral binding is a column of small edges, not one clean line, so the line search missed it and outlined the whole spread. `QuadFinder` now also looks for dense near-vertical edge bands (all edge pixels vote, smoothed over 7 px) and offers them as left/right candidates; their support is "any edge near the band". Scoring changed a little (picture-border sides trusted 0.3, size counts less) so the page beside the spiral beats the spread.
- Checked in Python first, then ported: on the three phone frames of the spiral notebook, the notebook photos and the fold notebook the outline is the right page with its left edge along the spiral/fold. Live search now runs every 150 ms (`camera_service_impl.dart`).
- `quad_finder_test.dart` expectations updated for the right-page result.

---

## 2026-12-03 27:00 - New page detector: straight edges instead of a bright blob

- The user's phone showed the outline, but it was wrong on notebooks (the bright-blob search merged both pages, grabbed the keyboard or cut corners). Replaced the main method with `data/services/quad_finder.dart`: Sobel edges -> Hough lines -> try every top/bottom/left/right combination -> pick the best by edge support on all four sides, size, light-inside-vs-outside and an even inside (a keyboard is not even). The picture border counts as a weak line, so a page running out of the picture still works. The old blob search stays as a fallback for photos (`DocumentDetector.detect`).
- Prototyped in Python first on the four screenshot frames from the phone (overlay and label painted out), the two notebook photos and the desk page: tight outlines on all. Live frames use it directly (`detectGray`, rotation done on the brightness array). Search now starts at once and repeats every 300 ms.
- Tests: `test/data/services/quad_finder_test.dart` runs the real phone frames (`test/fixtures/frames/`). The synthetic "two pages joined by a bridge" test now accepts one clean outline (a spread outlined as one sheet is fine). All tests pass.
- Known limit: for a spiral notebook whose left page is cut off by the picture edge, the outline covers the visible spread; with the fold visible and both pages in view it picks the right page.

---

## 2026-12-03 26:00 - Camera lag and missing outline (found by reading, not yet tried on the phone)

- Likely cause of no outline: the edge search was started from a closure inside the camera class, which can pull the whole camera object into the isolate message; sending fails and was swallowed, so every frame silently gave nothing. Now a static function (`_search`) with only plain data, and failures are printed.
- Lag: 1080p frames were copied to Dart about 30 times a second. HD is now 720p (SD 480p) and the edge search runs every 400 ms.
- New test: `detectGray` on a rotated sensor frame inside an isolate. Not tried on a real phone yet (installing on the connected phone was not allowed).

---

## 2026-12-03 25:30 - Back to the design: live camera with edge preview

- My mistake: replacing the Camera screen with the phone's camera app threw away the design (live preview, amber page outline, "Document detected"). Rebuilt as in the Camera artboard: `ScanPage` with top bar (close, flash, HD/SD, more > gallery), live preview, outline over it, page-counter thumbnail + Modify, Undo, round shutter, Complete. Shutter is manual; there is no auto capture.
- `domain/services/camera_service.dart` + `data/services/camera_service_impl.dart` (`camera` plugin). About 4 frames per second, one brightness image is shrunk to 360 px and searched with `DocumentDetector.detectGray` in an isolate; the outline holds for 2 missed frames to avoid flicker. After the shutter the full photo is searched again (live outline, then full page as fallbacks). `ScanCameraController` holds the state; `QuadOverlay`, `CaptureButton`, `PageCounterThumb` are small widgets.
- The camera permission is back (`CAMERA`, asked on first scan, camera not required); removed `ScannerService`, `ScanDocument`, `image_picker` camera path. Closing after taking pages asks to discard.
- Viewer: Zoom button restored. Me: Privacy tile restored (dialog).
- 84 tests pass (scan flow uses a fake camera), analyze clean. NOT tried on a real phone yet; no APK built.

---

## 2026-12-03 24:00 - No more auto capture: own camera flow

- Google's ML Kit scanner captures automatically and has no switch to turn that off, so `cunning_document_scanner` was removed (also removes ML Kit from the app, smaller download). Scan now opens the phone's camera app through `image_picker` (manual shutter, no permission). After the photo, the app finds the page edges itself (`ScanDocument` runs `detectDocument`, full photo if none found) and opens the editor; Add page takes more photos; Crop > Auto-detect still works.
- **Discard crash:** could not reproduce. Widget tests now run scan -> editor -> back -> Discard, Android back button, and Add page + Retake + Discard (`test/presentation/scan_flow_test.dart`): no exception. Waiting for the exact steps/screen from a real phone.
- 82 tests pass, analyze clean. No APK built.

---

## 2026-12-03 23:30 - Scan goes straight to the scanner; auto-detect fixed on real notebook photos

- **Navigation:** the "Scan with your camera" explainer screen was shown on every scan. Removed (`camera_permission_view.dart` and its strings deleted). Scan now opens the scanner immediately; if it cannot start (e.g. camera blocked) the screen shows the message with Retry and gallery import. Cancelling the scanner goes back. Test rewritten (mocks the scanner channel to report "camera refused").
- **Auto-detect accuracy:** tested on your two spiral-notebook photos (dark map desk, neighbouring page joined through the spiral). First version merged the two pages. Fixes in `document_detector.dart`: opening (erode + grow back, box radius 11 at 360 px) cuts thin bridges such as spirals; the light/dark cut is moved 30% towards the page tone; corners pushed out 1.5% to undo the trimming. Result: both photos give the right-hand page with corners within a few percent of the real ones (checked on an overlay). New test: two pages joined by a thin link. 80 tests pass, analyze clean. No APK was built in this step (as requested).
- Prototype done in Python/OpenCV first, then ported to pure Dart (no OpenCV in the app, so no size increase).

---

## 2026-12-03 22:30 - Real edge detection, app size check, permission explanation

- **Auto-detect crop is now real** (before it was only a 4% inset; my mistake for not saying clearly). `data/services/document_detector.dart`: shrinks the photo, blurs it, splits light/dark with Otsu's threshold, takes the biggest four-sided blob and uses its extreme points as corners (tries white-on-dark and dark-on-light). New `ImageProcessor.detectDocument`, runs in an isolate; the Crop screen shows a spinner, and a message with "drag by hand" when no page is found. 3 synthetic tests + checked on a generated desk photo (corners within 1% of the truth). 79 tests pass. Limits: no perspective fix, white paper on a white desk or very cluttered photos fail (message shown). Camera scans from Google's scanner already come cropped.
- **App size:** the 82 MB APK holds 3 phone architectures. Per phone (what Play delivers from the .aab): arm64 27.9 MB, arm32 23.9 MB. Release build now uses `--obfuscate --split-debug-info`. Details in `Doc/06-release.md` section 6.
- **First-run permission:** nothing is asked at app start because Android only asks when a feature needs it. NoteScan itself needs none (Google's scanner screen / the system camera ask for the camera by themselves, pickers need no permission). Checked on the emulator: Scan opens the system camera screen without any NoteScan permission.

---

## 2026-12-03 21:40 - Phase 6 done: performance, end-to-end test, README, final build

- **Performance (6.2):** all image work (filters, rotate, crop, thumbnails, PDF building, PDF page rendering) already runs in isolates; lists use 360 px thumbnails decoded at 480 px; editor and crop previews are now decoded at max 1440 px wide so large camera photos do not fill memory.
- **Integration test (6.3):** `test/integration/scan_save_export_test.dart` runs the real flow on real files and an in-memory database: two drafts (filter + rotation) -> save -> pages and files exist -> export PDF (starts with %PDF) and PNG (2 files) -> delete removes the files. Plus the 75 earlier tests: 76 pass.
- **README (6.5)** rewritten (structure, rules, run/test/build). **Final checks (6.6):** analyze clean, 76 tests pass, `.aab` and release `.apk` build.
- **Left for you:** create the upload keystore, host the privacy policy, store screenshots, try the camera scan and denied-camera message on a real phone, then upload `build/app/outputs/bundle/release/app-release.aab`.

---

## 2026-12-03 21:00 - Camera/permission fix: app now declares zero permissions

- Found that the Android scanner is Google's Play-services screen, which asks for the camera itself, so NoteScan's own `CAMERA` permission was unused (Play asks for a justification for unused permissions). Removed it (`tools:node="remove"`); the merged release manifest has no permissions.
- "Denied forever" = the user refused so often that Android stops showing the popup. The Scan screen now says exactly where to switch the camera on (Settings > Apps > NoteScan > Permissions) and offers Retry + gallery import. Explainer screen reworded (no longer claims NoteScan asks for permission).
- Analyze clean, 75 tests pass, release .aab builds. The camera path itself needs a real-phone check (emulator has no Google scanner).

---

## 2026-12-03 20:10 - Phase 6 (part 1): Play Store permissions and release setup

- **Permission audit:** release manifest now has only `CAMERA` (asked on first scan; `required=false` so gallery-only devices can install). `permission_handler` was unused and was removed from `pubspec.yaml`. No storage permission needed (system pickers / save dialog). `INTERNET` and `ACCESS_NETWORK_STATE`, added by libraries, are removed with `tools:node="remove"` (app is offline). Verified in the merged release manifest.
- **Privacy:** `allowBackup=false` + backup/data-extraction rules so documents are never cloud-backed-up (`res/xml/`); plugin conflict solved with `tools:replace`.
- **Application ID:** `com.example.note_scan` is rejected by Play. Now `com.notescan.app` (namespace, MainActivity package moved). Must be final before the first upload.
- **Signing:** `build.gradle.kts` reads `android/key.properties` (git-ignored; template `key.properties.example`); falls back to the debug key when missing. R8 shrinking + resource shrinking on for release (`proguard-rules.pro`).
- **Icon:** new launcher icon (adaptive + legacy, all densities) drawn by `scripts/make_icons.py`; 512 px store icon in `store/`.
- **Store files:** `Doc/06-release.md` (permissions table, upload steps, Data safety answers), `store/privacy-policy.md`, `store/listing.md`.
- **Checked:** `flutter build appbundle --release` (73 MB .aab) and release APK on the emulator: import, editor, save, PDF export and share sheet all work with R8 on. Analyze clean, 75 tests pass.
- **Not done / needs you:** create the upload keystore, host the privacy policy and fill in your contact, store screenshots, camera and denied-permission check on a real phone. Remaining Phase 6: 6.2 performance pass, 6.3 integration test, 6.5 final README, 6.6 final checks.

---
## 2026-12-03 19:30 - Phase 5 done: screens connected to real data

- **Settings (5.1):** theme, export quality, page size, sort and grid/list are stored in the database and applied at start. Me shows real storage use (bytes, documents, pages).
- **Home / Files (5.2):** recents, folders (create, filter, move), search, sort, grid/list and multi-select all come from the database; thumbnails show the first page.
- **Scan (5.3, 5.6):** the fake camera was removed. Smart Scan opens the native scanner (`cunning_document_scanner`, handles camera permission); gallery images and PDFs (rendered with pdfrx) go into the same editor. Save creates files, thumbnails and database rows.
- **Editor (5.4):** one editor session for new documents, add-page and edit-existing. Non-destructive: original + filter + rotation + crop. Order is rotate, then crop, then filter. Rotating also turns the crop (`CropQuad.rotatedClockwise`). Crop screen has four draggable corners (22 px margin so edge handles can be touched). Auto-detect is only a 4% inset for now (no edge detection yet).
- **Document screen (5.5):** rename, delete, move to folder, edit, add pages, move page earlier/later, delete page.
- **Export / share / viewer (5.7, 5.8):** PDF/PNG/JPG with quality, page size and range; Share and Save-to-device (`FileSaveService`, `SaveExport`). PDF viewer uses pdfrx. Export page/route removed (the sheet does it).
- **Tools (5.9):** Scan, Images to PDF and PDF to Images work; the rest are marked Soon.
- **Structure:** placeholder folder deleted; new `tools/model/app_tool.dart`, `import_actions.dart`, `choice_sheet.dart`, `Notice` helper, `NothingToEdit`, `storage_controller.dart`, `pdf_pages_service`, `file_save_service`.
- **Checked on emulator:** import, rotate, B&W, crop drag + apply, save, document screen, export sheet. **Not checked:** native scanner (emulator), PDF import, share/save dialogs, light mode visually (only in tests).
- **Tests:** 75 pass (all screens at 3 sizes light/dark, real-data flows, crop rotation), `flutter analyze` clean.
- Known gaps: auto-detect edges, Save-to-device asks once per file for PNG/JPG, viewer search/zoom buttons removed, Tools search is a no-op.

---

## 2026-12-03 18:10 - Phase 4 done: domain + data layers

- **Core:** sealed `Failure` family, `Result<T>` (Ok/Err, map, then, guard), date and file helpers.
- **Domain (pure Dart):** entities (Document, ScanPage, Folder, CropQuad, ExportOptions, AppSettings, PageDraft), enums, repository + service interfaces (added `StorageService` and `ImportService`), and one small use-case class each for documents, folders, scan/import, editing (filter, rotate, crop) and export/share.
- **Data:** Drift database (documents, pages, folders, tags, document_tags, app_settings), DAOs, mappers, `FileStorage` (files named by page id under `scans/{documentId}/`), repository implementations, and services: scanner (cunning_document_scanner), image processor (`image` package in an isolate, non-destructive: original + edit parameters), PDF builder (`pdf`), share (share_plus), import (image_picker, file_picker).
- **Wiring:** `app/providers/data_providers.dart` and `usecase_providers.dart`, exported from `app_providers.dart`. Screens are not connected yet (Phase 5).
- **Tests:** 59 new unit tests (Result, entities, use cases with mocktail, repositories on an in-memory database, file storage, image operations, PDF output). Total 70 pass, `flutter analyze` clean.
- Guide steps 3.17 and 4.2-4.11 ticked. Not done: PDF to image rendering for PDF import (Phase 5), persisted theme mode.

---
## 2026-12-03 16:27 - Inter font bundled

- Downloaded Inter (variable font, 0.88 MB) from the google/fonts repository into `assets/fonts/Inter.ttf` with its licence `OFL.txt`; registered in `pubspec.yaml` and set as the app font (also on the splash). Works offline.
- Checked on emulator; analyze clean, 11 tests pass.

---

## 2026-12-03 16:24 - UI polish pass after real-device (emulator) review

- **Splash:** column was not centred (everything sat on the left). Now centred as in the design, footer 32 from the bottom; native Android launch screen is amber (no black flash).
- **Theme selector / Export:** removed Material SegmentedButton borders. New shared `AppSegmented` (grey track, no borders, amber selected pill) and `AppChoiceChip` (36 high, check when selected). Export sheet: single Page size row ('A4 - 210 x 297 mm'), custom drag handle, 52% scrim, full-width slider.
- **Text:** Material 3 letter-spacing removed from every text style (text looked stretched everywhere).
- **FAB:** amber (was dark container colour), 60x60, radius 18 (theme).
- **Bottom nav:** hand-built to match design (56x30 pill, same outline icon when selected, top line).
- **Tools:** added search button in the header. **Files:** chevron after 'All (n)', select icon. **Crop:** chips (Auto-detect, Full page, Rotate) + mid-edge handles. **Thumbnails:** border drawn in front of the paper; selected filter now shows the 3px amber border.
- Checked on emulator: splash, Home, Files, Tools, Me, Camera, Editor, Crop, Document, Export sheet. analyze clean, 11 tests pass.
- Not done: Inter font (design uses Inter, app uses Roboto) - needs a font file download, waiting for approval.

---

## 2026-12-03 15:49 - Android build fixed (first successful debug APK)

- Updated AGP to 9.3.1, Kotlin plugin to 2.4.20 and Gradle to 9.5.0 (match Flutter 3.50 template).
- Set `compileSdk = 37` in `android/app/build.gradle.kts` (needed by permission_handler_android).
- Shader/file-write errors came from two builds sharing `build/`; stopped daemons, ran `flutter clean`, one build only.
- Result: `flutter build apk --debug` OK (about 11 min first build).
- Rule: never run two Flutter builds at the same time.

---


## 2026-12-03 14:50 · Phase 3 complete (awaiting sign-off) · All feature UIs with placeholder data
- **3.11** document: editable title (rename dialog), 2-column page grid with numbers + dashed Add page tile, overflow menu (View as PDF, Rename, Move to folder, Delete confirm), bottom actions with Export.
- **3.12** export: `ExportOptionsPanel` (PDF/PNG/JPG, quality slider with live size estimate, page size, page range, Save/Share) used both as a bottom sheet (from Document) and a full page (`/export` from Tools/Settings).
- **3.13** viewer: vertical PageView of placeholder pages, 'Page x of y' pill, thumbnail strip that jumps to a page, Share PDF.
- **3.14/3.15** Dialogs and sheets (rename, delete confirm, move to folder, sort) exist in `presentation/core` and are wired from Files and Document. Empty (Home, Files) and no-results states done. `LoadingView` and `ErrorView` are built but not shown anywhere yet (they need real async data in Phase 5).
- **3.16** Added `test/presentation/all_screens_test.dart`: opens all 10 routes in light and dark at 360x740, 390x844 and 412x915 and fails on any overflow or exception; plus interaction tests (scan permission, files grid/select/sort/search, empty preview, export sheet). **11 tests pass**, `flutter analyze` clean.
- Bugs found and fixed by the tests: duplicate FAB hero tags between Home and Files; export page-size row and summary row overflowed at 360 px.
- Removed the temporary `stub_page.dart`. Tick 4.1 (enums created early).
- **Not done / known gaps:** not yet run on a real device or emulator (Android SDK tools were still installing); colours/spacing were matched by eye to the design canvas, not pixel-compared; Viewer has no entry from Tools yet.
- **3.17 is open:** waiting for the user to review the UI and sign off before Phase 4.

## 2026-12-03 14:46 · Phase 3 in progress · Steps 3.1-3.10 built (analyze clean)
- **3.1** Placeholder data in `presentation/core/placeholder/` (documents, folders, tools, providers). `Me > Preview empty state` switch is TEMPORARY (removed in Phase 5).
- **3.2** Shared widgets in `presentation/core/`: app_button, app_search_bar, app_bottom_nav_bar, bottom_action_bar, document_tile, document_grid_card, page_thumbnail (painted paper), page_filter_style, section_header, tool_tile, empty_state, loading_view, error_view, confirm_dialog, rename_dialog, move_to_folder_sheet, sort_options_sheet.
- **Early 4.1:** added `domain/enums` `page_filter`, `export_format`, `sort_option` (needed by the UI). Added `core/app_theme_ext.dart` (context.colors / primaryText / softFill...).
- **3.3-3.5** splash, main shell, home (search, 4 quick actions with disabled Extract Text, recents, FAB, empty state).
- **3.6** files: header with search, action tiles, folders, All(n) toolbar, sort sheet, grid/list toggle, multi-select with move/delete bar, no-results and empty states.
- **3.7** tools: Scan/Import/Convert sections with Soon tiles. **3.8** me: working theme selector, settings tiles, storage card, about.
- **3.9** scan: camera permission explainer then a painted fake viewfinder (outline, page counter, shutter, Complete).
- **3.10** editor: working filter strip, rotate, pager, compare (hold), delete confirm; crop: 4 draggable corners with Auto-detect / Full page / Reset.
- Fix: Complete button overflowed a fixed-width box, now uses flexible space; save button in editor is an IconButton.
- Next: 3.11 document, 3.12 export, 3.13 viewer, 3.14-3.16.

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








