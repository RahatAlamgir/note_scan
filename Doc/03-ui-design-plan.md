# NoteScan – UI Design Plan (for Claude Design Artifacts)

Goal: have Claude design every screen as a clickable **Artifact** (HTML page in a phone frame) **before** we write Flutter code. We review and approve designs first, then translate them to Flutter widgets.

## 1. How we use Artifacts

1. **Design system artifact first** (colors, type, components) so every screen looks consistent.
2. **One artifact per screen group**, built on that design system.
3. **One prototype artifact** linking screens into a clickable flow.
4. We comment/adjust, then freeze the design. Flutter code follows the frozen design.

Before generating, Claude loads the `artifact-design` skill and runs the Artifact quickstart.

## 2. Design brief (shared context for every prompt)

- **App:** NoteScan, a document scanner. Friendly, fast, uncluttered.
- **Reference:** CamScanner screenshots in `Doc/ScreenShot/CamScanner SS/` (layout ideas only; do NOT copy branding, icons or text).
- **Frame:** Android phone, 390 x 844 portrait, status bar and gesture bar included.
- **Style:** Material 3, rounded corners (12-16px), soft elevation, generous spacing.
- **Theme:** amber/orange primary. Light and dark mode (toggle in the artifact).
- **Tone:** no ads, no upsell banners, no AI badges in v1.

### Proposed palette (adjustable)
| Role | Light | Dark |
|---|---|---|
| Primary | `#FFA000` amber | `#FFB300` |
| On primary | `#1F1300` | `#1F1300` |
| Primary container | `#FFE0A3` | `#5C3D00` |
| Accent (secondary) | `#FB8C00` orange | `#FFA726` |
| Background | `#FFFBF5` | `#121212` |
| Surface | `#FFFFFF` | `#1E1E1E` |
| Surface variant | `#F5EEE3` | `#2A2A2A` |
| Text primary | `#1C1B1F` | `#ECE6DD` |
| Text secondary | `#6B6459` | `#A89F91` |
| Error | `#B3261E` | `#F2B8B5` |
| Success | `#2E7D32` | `#81C784` |

Typography: Inter or Roboto (Material default). Sizes: 28 title, 20 headline, 16 body, 14 secondary, 12 caption.

## 3. Screen inventory

| ID | Screen | Key elements |
|---|---|---|
| S01 | Splash | Logo, app name |
| S02 | Home | Search bar, quick actions (Smart Scan, Import Images, Import Files, Extract Text*), Recents list, camera FAB, bottom nav |
| S03 | Files | Folder chips/cards, All (count), sort, grid/list toggle, select mode, Create Folder, Import |
| S04 | Tools | Sections: Scan, Import, Convert; icon grid |
| S05 | Me / Settings | Theme, export quality, default page size, storage used, about |
| S06 | Camera scan | Live preview, edge-detection outline, flash, page counter thumbnail, shutter, Complete |
| S07 | Editor | Page preview, page n/N, filter strip, Retake / Rotate / Crop / Delete, confirm |
| S08 | Crop | Image with 4 draggable corners, Auto-detect, Reset |
| S09 | Document view | Title (editable), page grid, bottom actions: Add, Edit, Share, Export |
| S10 | Export sheet | Format (PDF/PNG/JPG), quality slider, page size, page range, Share / Save |
| S11 | PDF viewer | Full-screen pages, page indicator, thumbnails drawer, share |
| S12 | Dialogs/sheets | Rename, Delete confirm, Move to folder, Sort options, Permission explainer |
| S13 | Empty / error states | No documents, no permission, export failed |

\* Extract Text is a later feature, so design it as a disabled "Soon" tile.

## 4. Artifact build order

| Step | Artifact | Contents | Output |
|---|---|---|---|
| A1 | `notescan-design-system` | Palette, typography, buttons, chips, list tile, cards, nav bar, FAB, dialogs, light + dark | Tokens we copy into `app_colors.dart` / `app_theme.dart` |
| A2 | `notescan-main-tabs` | S02, S03, S04, S05 with working bottom nav | Home/Files/Tools/Me |
| A3 | `notescan-scan-flow` | S06, S07, S08 | Camera, editor, crop |
| A4 | `notescan-document` | S09, S10, S11, S12 | Document, export, viewer, dialogs |
| A5 | `notescan-states` | S01, S13, onboarding-permission | Empty/error/loading |
| A6 | `notescan-prototype` | A2-A5 stitched into one clickable flow | Review and sign-off |

Each artifact: single HTML page, a phone frame in the center, light/dark toggle, realistic sample data (e.g. "Math Notes 03-12-2026", "Bank Receipt", "Lecture 5 – Physics"), tappable elements with simple transitions.

## 5. Prompt templates

### A1 – Design system
> Design the NoteScan design system as an artifact. Android Material 3, amber/orange theme (palette in Doc/03-ui-design-plan.md section 2). Show: color swatches (light + dark with a toggle), typography scale, buttons (filled, tonal, outlined, text, icon), chips, list tile with thumbnail, document card (grid), search bar, bottom navigation bar, FAB, bottom sheet, dialog, snackbar, filter-strip thumbnails, empty state. Include spacing/radius tokens. Output tokens as a copyable list at the bottom.

### A2 – Main tabs
> Using the NoteScan design system, design Home, Files, Tools and Me screens in a 390x844 phone frame with a working bottom nav. Home: search bar, four quick-action circles, "Recents" with 5 documents (thumbnail, name, date, page count, checkbox), camera FAB. Files: folder cards, "All (24)" header with sort and grid/list toggle. Tools: grouped icon grid (Scan, Import, Convert). Me: settings list. Light/dark toggle. Reference layout only from Doc/ScreenShot/CamScanner SS/.

### A3 – Scan flow
> Design the scan flow: camera screen with live viewfinder placeholder, detected-edges outline, top bar (close, flash, more), page-count thumbnail with "Modify", big shutter button, "Complete" pill. Then the editor screen: page preview, page indicator 1/3, filter strip (Original, Lighten, Enhance, B&W) with selected state, bottom toolbar (Retake, Rotate, Crop, Delete) and a confirm button. Then the crop screen with four draggable corner handles.

### A4 – Document, export, viewer
> Design the document screen (editable title, 2-column page grid with page numbers, bottom actions Add / Edit / Share / Export), the export bottom sheet (format segmented control PDF/PNG/JPG, quality slider, page size, page range, Share and Save buttons), the PDF viewer (full page, page x/y, thumbnail strip), and dialogs (rename, delete, move to folder).

### A5 – States
> Design splash, camera-permission explainer, empty Home (no documents yet), no search results, and export-failed error states.

### A6 – Prototype
> Combine the approved screens into one clickable prototype: Home -> camera -> editor -> save -> document -> export -> share sheet; Files -> document; Tools -> import.

## 6. Design rules (checklist for every artifact)

- [ ] Touch targets at least 48px, text contrast at least 4.5:1 in both themes
- [ ] Uses only tokens from A1 (no one-off colors)
- [ ] Bottom nav visible only on the 4 main tabs
- [ ] Every list has an empty state
- [ ] One primary action per screen
- [ ] Works at 360 and 412 widths (no clipped text)
- [ ] Real sample content, no "Lorem ipsum"
- [ ] No third-party logos or CamScanner branding

## 7. Hand-off to Flutter

For each approved artifact we record:
1. Final color / spacing tokens -> `core/theme/`
2. Reusable components -> `core/widgets/`
3. Screen -> widget tree sketch -> `presentation/<feature>/`

Then screens are built one at a time in the Flutter project, in the order A1 -> A2 -> A3 -> A4 -> A5.
