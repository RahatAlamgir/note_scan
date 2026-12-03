# NoteScan – System Design

A Flutter document scanner (CamScanner-style): scan paper, edit, export PDF/PNG/JPG, share, and read PDFs.
Target: **Android first** (iOS later). **Offline-first**, no accounts, no cloud in v1.

## 1. Scope

### v1 scope (minimum first version)
| # | Feature |
|---|---------|
| 1 | Smart scan: camera + auto edge detection, multi-page |
| 2 | Import images from gallery, import PDFs from storage |
| 3 | Page editor: crop, rotate, filters (Original, Lighten, Enhance, B&W) |
| 4 | Document: name, page grid, reorder, delete page, add page |
| 5 | Export: PDF, PNG, JPG (quality option) |
| 6 | Share via system share sheet (Mail, Messenger, Classroom, Drive...) |
| 7 | PDF reader (open any PDF, also scanned ones) |
| 8 | Home (recents), Files (folders, sort, grid/list, search), Tools, Me/Settings |
| 9 | Light + dark theme (amber/orange) |

### Later
OCR / Extract Text, ID card mode, signature, PDF merge/split/compress, password-protect PDF, cloud sync, collage.

### Out of scope
AI features, accounts/login, ads, subscriptions.

## 2. Architecture – Layered

```
┌─────────────────────────────────────────────┐
│ Presentation  (screens, widgets, Riverpod)  │  knows: Domain
├─────────────────────────────────────────────┤
│ Domain        (entities, use cases,         │  knows: nothing (pure Dart)
│                repository interfaces)       │
├─────────────────────────────────────────────┤
│ Data          (repo impls, SQLite, files,   │  knows: Domain
│                scanner/PDF/share services)  │
└─────────────────────────────────────────────┘
        Core: theme, router, constants, utils, shared widgets
```

**Rules**
1. Presentation depends only on Domain. It never touches the database, files or plugins directly.
2. Domain is pure Dart (no Flutter imports). Easy to unit-test.
3. Data implements the repository interfaces from Domain.
4. Dependencies are wired with Riverpod providers (one place: `app/app_providers.dart`).
5. Errors are modeled (`Failure` types), not thrown raw into the UI.

## 3. State management – Riverpod

- `flutter_riverpod` (with `riverpod_annotation` + generator optional).
- **Providers** expose repositories and services (dependency injection).
- **Notifiers / AsyncNotifiers** hold screen state (e.g. `DocumentListNotifier`, `EditorNotifier`).
- UI uses `ref.watch` and renders `AsyncValue` (loading / error / data).
- Settings (theme mode, sort order, view mode, export quality) are persisted and exposed as notifiers.

## 4. Domain model

```
Document
  id, name, createdAt, updatedAt, folderId?, pages: List<ScanPage>, tags

ScanPage
  id, documentId, index, originalPath, processedPath, thumbnailPath,
  filter (enum), rotation (0/90/180/270), cropCorners (4 points, normalized)

Folder
  id, name, createdAt, parentId?

ExportOptions
  format (pdf|png|jpg), quality (1-100), pageSize (A4|Letter|Original), pageRange?
```

Pages store the **original** image plus edit parameters (non-destructive). The processed image is regenerated from these, so crop/filter can be changed again at any time.

## 5. Use cases (Domain)

`ScanDocument`, `ImportImages`, `ImportPdf`, `SaveDocument`, `GetDocuments`, `SearchDocuments`, `RenameDocument`, `DeleteDocument`, `MoveToFolder`, `CreateFolder`, `ReorderPages`, `AddPage`, `DeletePage`, `ApplyFilter`, `CropPage`, `RotatePage`, `ExportDocument`, `ShareDocument`.

Each is a small class with one `call()` method.

## 6. Data layer

| Concern | Choice | Why |
|---|---|---|
| Metadata DB | **drift** (SQLite) | Typed queries, relations (document → pages → folder), search |
| Files | App documents dir via `path_provider` | Originals, processed images, thumbnails, exports |
| Camera | `camera` (live preview, frames every ~250 ms) + own edge detection (`quad_finder.dart`: edges + straight lines; `document_detector.dart`: wrapper + brightness fallback) | Matches the Camera design: live outline, manual shutter, no auto capture |
| Image processing | `image` package, run in an **isolate** (`compute`) | Filters without freezing the UI |
| PDF create | `pdf` | Multi-page PDF from images |
| PDF view | `pdfrx` | Free, fast renderer; also gives page thumbnails |
| Share | `share_plus` | Native share sheet |
| Pick files/images | `file_picker`, `image_picker` | Import |
| Permissions | asked by the `camera` plugin on first scan | Camera only |

### Storage layout on device
```
<app documents>/
  scans/<documentId>/
    original_<n>.jpg
    processed_<n>.jpg
    thumb_<n>.jpg
  exports/            (temporary, cleaned up)
  notescan.sqlite
```

### Database tables
`documents`, `pages`, `folders`, `tags` (+ `document_tags`). Foreign keys with cascade delete.

## 7. Key flows

**Scan → Save**
```
Home FAB → ScanScreen (live camera, several pages) → Complete → editor
→ EditorScreen (crop / rotate / filter per page, add more pages)
→ ✓ Save → SaveDocument use case
→ copy files, make thumbnails, insert DB rows → Document screen
```

**Export / Share**
```
Document screen → Share → choose format (PDF / PNG / JPG) + quality
→ ExportDocument use case builds file(s) in temp
→ share_plus opens system share sheet
```

**Open PDF**
```
Import Files / "Open with" → file_picker → PdfViewerScreen (pdfrx)
→ optional: "Save to my documents"
```

## 8. Navigation

`go_router`, with a bottom-nav shell (StatefulShellRoute):

| Tab | Screen |
|---|---|
| Home | Search, quick actions, recents, camera FAB |
| Files | Folders + all docs, sort, grid/list, multi-select |
| Tools | Grid of tools (Scan, Import, Convert) |
| Me | Settings (theme, quality, storage, about) |

Full-screen routes (outside the tabs): `/scan`, `/editor`, `/document/:id`, `/viewer`, `/export`.

## 9. Cross-cutting concerns

- **Permissions:** request camera lazily on first scan, with a friendly explanation screen; handle "denied forever" by linking to settings.
- **Performance:** thumbnails for lists; large images downscaled for preview; heavy work in isolates.
- **Error handling:** `Failure` classes; UI shows snackbar/dialog with retry.
- **Privacy:** all data stays on device; no analytics in v1.
- **Theming:** one `AppTheme` (light/dark) built from a single amber seed palette; Material 3.
- **Testing:** unit tests for use cases and repositories (fake data sources), widget tests for key screens, a few integration tests for scan → save → export.
- **Localization:** `flutter_gen_l10n` ready from day one (English first; Bangla later).

## 10. Build phases

1. **Foundation:** structure, theme, router, DI, DB schema.
2. **Core loop:** scan → edit → save → document list.
3. **Export:** PDF, PNG, JPG, share.
4. **Reader:** PDF viewer + import PDF/images.
5. **Polish:** folders, search, sort, select, settings, dark mode.
6. **Extras:** OCR, signature, ID card mode, PDF tools.
