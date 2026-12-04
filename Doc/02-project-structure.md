# NoteScan – Project Structure

Layered architecture (core / domain / data / presentation), with the presentation layer arranged like the `crafty_bay` course project:

- **`presentation/core/`** holds the **reusable widgets** shared by many features.
- **Every feature** has exactly three folders: **`view/`**, **`controller/`**, **`widgets/`**.
- **Many small files, one job each.** No file holds a whole feature.

```
note_scan/
├── lib/
│   ├── main.dart                         # init, then runApp(ProviderScope(NoteScanApp))
│   │
│   ├── app/                              # app root wiring
│   │   ├── note_scan_app.dart            # MaterialApp.router, theme, locale
│   │   ├── app_providers.dart            # app-wide Riverpod providers (db, services, repositories)
│   │   ├── app_router.dart               # go_router config
│   │   └── app_theme.dart                # light + dark ThemeData
│   │
│   ├── core/                             # constants and helpers, no feature logic
│   │   ├── app_colors.dart               # amber/orange palette
│   │   ├── app_typography.dart
│   │   ├── app_spacing.dart              # spacing + radius
│   │   ├── app_strings.dart              # every user-visible text
│   │   ├── app_assets.dart               # asset paths
│   │   ├── app_constants.dart
│   │   ├── app_routes.dart               # route names / paths
│   │   ├── errors/failures.dart
│   │   └── utils/                        # date_formatter, file_utils, result
│   │
│   ├── domain/                           # pure Dart, NO Flutter imports
│   │   ├── entities/                     # document, scan_page, folder, export_options
│   │   ├── enums/                        # page_filter, export_format, sort_option
│   │   ├── repositories/                 # interfaces only
│   │   ├── services/                     # interfaces: camera, image_processor, pdf, share
│   │   └── usecases/
│   │       ├── scan/  documents/  folders/  editing/  export/
│   │
│   ├── data/                             # implements domain
│   │   ├── database/                     # app_database, tables/, daos/ (drift)
│   │   ├── models/                       # DB <-> entity mappers
│   │   ├── repositories/                 # *_repository_impl
│   │   ├── services/                     # *_service_impl
│   │   ├── docx/                         # Word (.docx) reader + page drawing (see below)
│   │   ├── pptx/                         # PowerPoint (.pptx) reader + slide drawing (see below)
│   │   └── storage/file_storage.dart
│   │
│   └── presentation/
│       ├── core/                         # REUSABLE widgets (shared by features)
│       │   ├── app_button.dart           app_search_bar.dart
│       │   ├── app_bottom_nav_bar.dart   bottom_action_bar.dart
│       │   ├── document_tile.dart        document_grid_card.dart
│       │   ├── page_thumbnail.dart       section_header.dart
│       │   ├── empty_state.dart          loading_view.dart
│       │   └── error_view.dart           confirm_dialog.dart
│       │
│       └── feature/
│           ├── splash/    view/ controller/ widgets/
│           ├── main/      view/ controller/ widgets/     # bottom-nav shell
│           ├── home/      view/ controller/ widgets/
│           ├── files/     view/ controller/ widgets/
│           ├── tools/     view/ controller/ widgets/
│           ├── settings/  view/ controller/ widgets/     # settings
│           ├── scan/      view/ controller/ widgets/
│           ├── editor/    view/ controller/ widgets/     # editor + crop
│           ├── document/  view/ controller/ widgets/
│           ├── export/    view/ controller/ widgets/
│           └── viewer/    view/ controller/ widgets/     # PDF reader
│
├── test/            domain/  data/  presentation/
├── integration_test/
├── assets/          images/  icons/  fonts/
├── Doc/             01-system-design.md  02-project-structure.md  03-ui-design-plan.md  ScreenShot/
├── android/  ios/
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

## What lives inside each feature folder

| Folder | Contains | Example (`home`) |
|---|---|---|
| `view/` | Full pages (`*_page.dart`) | `home_page.dart` |
| `controller/` | Riverpod notifiers for this feature (`*_controller.dart`) | `recent_documents_controller.dart` |
| `widgets/` | Small widgets used **only** by this feature | `quick_action_grid.dart`, `quick_action_item.dart`, `home_search_bar.dart` |

**Where does a widget go?**
- Used by one feature only → that feature's `widgets/`.
- Used by two or more features → move it to `presentation/core/`.

## Feature map

| Feature | Page(s) | Controller(s) |
|---|---|---|
| splash | `splash_page` | `splash_controller` (startup init) |
| main | `main_page` (tabs shell) | `main_tab_controller` |
| home | `home_page` | `recent_documents_controller` |
| files | `files_page` | `files_controller`, `folders_controller` |
| tools | `tools_page` | `tools_controller` |
| settings | `settings_page` | `settings_controller` |
| scan | `scan_page` | `scan_controller` |
| editor | `editor_page`, `crop_page` | `editor_controller` |
| document | `document_page` | `document_controller` |
| export | `export_sheet` (bottom sheet, no page) | `export_controller` |
| viewer | `pdf_viewer_page` | (none; builds the PDF via `exportDocumentProvider`) |

## Naming conventions
- Files `snake_case.dart`, one public class per file.
- Pages end in `_page.dart`, controllers in `_controller.dart`, repository implementations in `_repository_impl.dart`.
- Every text goes through `AppStrings`, every color through `AppColors`, every asset path through `AppAssets`. No hard-coded values in widgets.
- Each class gets a short `///` doc comment saying what it is for.

## Dependency direction
```
presentation ──▶ domain ◀── data
        └────────▶ core ◀────────┘
```
- `domain/` must not import Flutter, `data/` or `presentation/`.
- `presentation/` must not import `data/`; it gets everything through providers in `app/app_providers.dart`.

## Planned packages (pubspec)
`flutter_riverpod`, `go_router`, `drift` (SQLite is bundled by `sqlite3` 3.x, so no `sqlite3_flutter_libs`), `path_provider`, `path`, `image`, `pdf`, `pdfrx`, `share_plus`, `file_picker`, `image_picker`, `intl`, `uuid`.
Dev: `drift_dev`, `build_runner`, `flutter_lints`, `mocktail`.

## Phase 4 additions

- `domain/services/storage_service.dart` and `import_service.dart` (file storage and gallery/PDF picking) next to scanner, image processor, PDF and share services.
- `domain/usecases/documents/build_pages.dart` and `editing/reprocess_page.dart`: shared helpers used by save/add-page and by filter/rotate/crop.
- `data/services/image_ops.dart`: plain synchronous image functions, run in an isolate by `image_processor_impl.dart`.
- `data/services/quad_finder.dart` (page edges from straight lines) and `document_detector.dart` (calls it; brightness-blob fallback); `camera_service_impl.dart` feeds it live frames.
- `app/providers/data_providers.dart` and `usecase_providers.dart`: all wiring, exported by `app_providers.dart`.
- Page files are named by page id (`original_{id}`, `processed_{id}.jpg`, `thumb_{id}.jpg`) so reordering never renames files.
- Settings are key/value rows in the `app_settings` table.
- Drift `*.g.dart` files are generated (`dart run build_runner build`) and git-ignored.

## Word (.docx) support - `lib/data/docx/`

A .docx file is read and drawn with our own code (no converter library), so it works offline.

| Folder | Job |
|---|---|
| `model/` | Plain data: `DocxDocument` > sections > blocks (paragraph, table) > inlines (text, tab, picture, field); run / paragraph properties; borders |
| `parse/` | Unzip (`docx_package`), theme, styles, numbering (list labels), paragraphs + fields, tables (incl. table-style banding), drawings, sections / headers / footers. `docx_reader.dart` ties them together |
| `layout/` | Fonts (`font_map`), text pieces (`segments`), line breaking + indents + tab stops (`laid_paragraph`, `tab_solver`), tables, stacks (cells, headers), page cutting (`paginator`: widow/orphan, keep-with-next, repeated header rows, page breaks, sections) |
| `paint/` | `image_store` (decoded pictures), `page_renderer` (draws each page with Flutter's canvas and saves a PNG) |

- `domain/services/docx_pages_service.dart` (interface) and `data/services/docx_pages_service_impl.dart` plug it into the app. `domain/usecases/scan/import_file.dart` picks a PDF or Word file and gives page images; from there it is a normal document (view, filters, export PDF, share).
- Fonts: Word's Calibri / Times New Roman / Arial / Courier New are replaced by Carlito / Tinos / Arimo / Cousine (`assets/fonts/`, SIL OFL), which have the same letter widths, so lines and pages break where Word breaks them.
- Not drawn yet: text boxes and shapes, charts, SmartArt, equations, footnotes, columns, text wrapping around pictures (such pictures sit in the line), EMF / WMF pictures, old `.doc` files, and fonts that Word has but we do not bundle (e.g. Aptos is drawn with Carlito, so its line breaks can differ a little).
- Samples: `scripts/make_sample_docx.py` builds `test/fixtures/docx/sample.docx` and `features.docx`.

## PowerPoint (.pptx) support - `lib/data/pptx/`

Built on the Word code: slide text is turned into the Word model (paragraphs, runs, tables), so the same line-breaking, tab and table layout draws it.

| Folder | Job |
|---|---|
| `model/` | `Presentation` > `SlideModel` > nodes (shape, picture, table, line); fills, strokes, geometry |
| `parse/` | `ppt_context` (units, colour-map theme), `fill_parser` (fills, outlines, preset / free-form geometry), `text_levels` + `text_body_parser` (list levels, bullets, spacing, runs), `placeholder` (layout / master matching, text styles), `shape_parser` (shapes, groups, pictures, connectors), `table_parser` + `table_style` |
| `pptx_reader.dart` | Opens the package, walks slides, merges master + layout + slide, skips hidden slides |
| `paint/` | `geometry_path` (preset shapes to paths), `slide_renderer` (draws each slide and saves a PNG) |

- `domain/services/pptx_pages_service.dart` + `data/services/pptx_pages_service_impl.dart` plug it in; `import_file.dart` sends `.pptx` there and opens the result as a reader.
- Not drawn: charts, SmartArt, media, shadows / effects, WordArt, vertical text, EMF / WMF, old `.ppt`.
- Sample: `scripts/make_sample_pptx.py` builds `test/fixtures/pptx/sample.pptx`.
