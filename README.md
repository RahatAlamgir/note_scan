# NoteScan

A CamScanner-style document scanner built with Flutter. Android first, offline-first, no ads or accounts.

**Status:** Phase 4 done: domain + data layers (Drift database, file storage, scanner/image/PDF/share services, use cases) are built and unit-tested (70 tests). The screens still show placeholder data. Next: Phase 5 (connect screens to real data). See `Doc/05-progress-log.md`.

## Docs (read in this order)

| File | What it is |
|---|---|
| `Doc/01-system-design.md` | Scope, architecture, packages, key flows |
| `Doc/02-project-structure.md` | Folder layout and naming rules |
| `Doc/03-ui-design-plan.md` | Palette and screen list |
| `Doc/04-build-guide.md` | Step-by-step build checklist (tick boxes as we go) |
| `Doc/05-progress-log.md` | Every change, with timestamp, newest first |
| `Doc/design-artifact/` | Source of the UI design canvas |

## Structure

```
lib/
  main.dart                 entry point (ProviderScope)
  app/                      app root: theme, router, providers
  core/                     colors, spacing, strings, routes, constants
  presentation/
    core/                   reusable widgets (shared by features)
    feature/<name>/         view/ controller/ widgets/   (splash, main, home, files,
                            tools, me, scan, editor, document, export, viewer)
  domain/  data/            entities, repositories, services, use cases / Drift database, storage, services
test/                       widget and unit tests
assets/                     images/ icons/
```

Rules: many small files, one job each; text in `AppStrings`, colors in `AppColors`, spacing in `AppSpacing`; presentation never imports `data/`.

## Flutter 3.50 note

Import `package:material_ui/material_ui.dart` instead of `package:flutter/material.dart` (the latter is deprecated).

## Run

```powershell
flutter pub get
flutter run
flutter analyze
flutter test
```

Building an Android APK needs the Android cmdline-tools and accepted licenses (`flutter doctor --android-licenses`).


