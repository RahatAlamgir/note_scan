# NoteScan

A CamScanner-style document scanner built with Flutter. Android first, offline-first, no ads, no accounts, camera permission only. Scan or import pages, crop/rotate/filter, organise in folders, export PDF/PNG/JPG, share.

**Status:** all six phases done; v1.0.0 is ready for Google Play once you create the upload key (see `Doc/06-release.md`). The in-app camera (live page outline) must still be tried on a real phone. See `Doc/05-progress-log.md` for the full history.

## Docs (read in this order)

| File | What it is |
|---|---|
| `Doc/01-system-design.md` | Scope, architecture, packages, key flows |
| `Doc/02-project-structure.md` | Folder layout and naming rules |
| `Doc/03-ui-design-plan.md` | Palette and screen list |
| `Doc/04-build-guide.md` | Step-by-step build checklist |
| `Doc/05-progress-log.md` | Every change, with timestamp, newest first |
| `Doc/06-release.md` | Permissions, signing, Play Store checklist |
| `Doc/design-artifact/` | Source of the UI design canvas |
| `store/` | Play Store icon, listing text, privacy policy |

## Structure

```
lib/
  main.dart                 entry point (ProviderScope)
  app/                      app root: theme, router, providers (data + use cases)
  core/                     colors, spacing, strings, routes, errors (Failure/Result), utils
  domain/                   pure Dart: entities, enums, repository/service interfaces, use cases
  data/                     Drift database, file storage, repository + service implementations
  presentation/
    core/                   reusable widgets shared by features
    feature/<name>/         view/ controller/ widgets/   (splash, main, home, files, tools,
                            me, scan, editor, document, export, viewer)
test/
  domain/ data/             unit tests (use cases, repositories, image + PDF output)
  presentation/             widget tests (every screen, 3 sizes, light + dark)
  integration/              scan -> save -> export on real files
android/                    manifest (camera permission only), signing, icons
scripts/                    make_icons.py (launcher icons)
store/                      Play Store assets
```

Rules: layers go presentation -> domain <- data; presentation reaches data only through `app/providers`. Many small files, one job each. Text in `AppStrings`, colors in `AppColors`, spacing in `AppSpacing`. Editing is non-destructive: the original is kept and only filter, rotation and crop are stored (applied rotate -> crop -> filter).

## Flutter 3.50 note

Import `package:material_ui/material_ui.dart` instead of `package:flutter/material.dart` (the latter is deprecated).

## Word files

Import Files also opens Word (.docx) files. They are read and drawn by our own code in `lib/data/docx/` (details in `Doc/02-project-structure.md`), saved as pages, and can be exported to PDF like any scan. Bundled look-alike fonts (Carlito, Tinos, Arimo, Cousine, SIL OFL; see `assets/fonts/*/OFL.txt`) keep the line and page breaks the same as in Word.

## PowerPoint files

Import Files and "Open with" also accept PowerPoint (.pptx). Slides are drawn by our own code in `lib/data/pptx/` (it reuses the Word text layout), saved as pages and opened in the viewer; export to PDF works like any scan. Charts and SmartArt show as a grey "not shown" box.

## Run, test, build

```powershell
flutter pub get
flutter run                        # debug on a device or emulator
flutter analyze
flutter test                       # unit, widget and integration tests
flutter build apk --release        # installable APK
flutter build appbundle --release  # .aab for Google Play
```

Changing the Drift tables needs `dart run build_runner build`. Building for Android needs the Android cmdline-tools and accepted licenses (`flutter doctor --android-licenses`).
