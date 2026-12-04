import 'dart:ui' show Offset;

import 'package:flutter/painting.dart' show PaintingBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../../app/providers/data_providers.dart';
import '../../../../app/providers/usecase_providers.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../domain/entities/crop_quad.dart';
import '../../../../domain/entities/document.dart';
import '../../../../domain/entities/page_draft.dart';
import '../../../../domain/enums/page_filter.dart';
import '../../settings/controller/settings_controller.dart';

/// Normalised (0..1) crop corners: top-left, top-right, bottom-right, bottom-left.
typedef CropCorners = List<Offset>;

/// What the editor is editing.
enum EditMode {
  /// New pages that will become a new document.
  newDocument,

  /// New pages that will be added to an existing document.
  addToDocument,

  /// Pages that are already saved in a document.
  editDocument,
}

/// One page in the editor: the original image plus its edit parameters and
/// two preview files that are rebuilt when rotation or crop change.
class EditPage {
  const EditPage({
    required this.uid,
    required this.sourcePath,
    this.pageId,
    this.filter = PageFilter.original,
    this.filterAmount = defaultFilterAmount,
    this.rotation = 0,
    this.crop = CropQuad.full,
    this.rotatedPath,
    this.croppedPath,
  });

  /// Unique inside the session (used to match async preview results).
  final int uid;

  /// Original image file (never changed).
  final String sourcePath;

  /// Saved page id (null for new pages).
  final String? pageId;
  final PageFilter filter;

  /// Filter strength in percent.
  final int filterAmount;
  final int rotation;
  final CropQuad crop;

  /// Preview: original turned by [rotation], not cropped (shown on the crop screen).
  final String? rotatedPath;

  /// Preview: turned and cropped (shown in the editor).
  final String? croppedPath;

  bool get previewReady => croppedPath != null && rotatedPath != null;

  EditPage copyWith({
    PageFilter? filter,
    int? filterAmount,
    int? rotation,
    CropQuad? crop,
    String? rotatedPath,
    String? croppedPath,
    bool clearPreview = false,
  }) {
    return EditPage(
      uid: uid,
      sourcePath: sourcePath,
      pageId: pageId,
      filter: filter ?? this.filter,
      filterAmount: filterAmount ?? this.filterAmount,
      rotation: rotation ?? this.rotation,
      crop: crop ?? this.crop,
      rotatedPath: clearPreview ? null : (rotatedPath ?? this.rotatedPath),
      croppedPath: clearPreview ? null : (croppedPath ?? this.croppedPath),
    );
  }

  PageDraft toDraft() => PageDraft(sourcePath: sourcePath, filter: filter, filterAmount: filterAmount, rotation: rotation, crop: crop);
}

/// UI state of the editor and crop screens.
class EditorState {
  const EditorState({
    this.mode = EditMode.newDocument,
    this.documentId,
    this.documentName,
    this.folderId,
    this.pages = const [],
    this.pageIndex = 0,
    this.comparing = false,
    this.saving = false,
    this.cropCorners = EditorController.fullCorners,
    this.message,
    this.detecting = false,
    this.detected,
  });

  final EditMode mode;

  /// Target document for [EditMode.addToDocument] / [EditMode.editDocument].
  final String? documentId;

  /// Name typed by the user for a new document (null = default name).
  final String? documentName;
  final String? folderId;
  final List<EditPage> pages;
  final int pageIndex;

  /// While true the preview shows the unfiltered page.
  final bool comparing;
  final bool saving;

  /// Corners being dragged on the crop screen.
  final CropCorners cropCorners;

  /// True while the page edges are being searched.
  final bool detecting;

  /// Corners found by the last auto-detect (null if none yet).
  final CropCorners? detected;

  /// Last error text to show once (cleared by the screen).
  final String? message;

  int get pageCount => pages.length;

  EditPage? get current => pages.isEmpty ? null : pages[pageIndex.clamp(0, pages.length - 1)];

  PageFilter get filter => current?.filter ?? PageFilter.original;

  int get filterAmount => current?.filterAmount ?? defaultFilterAmount;

  EditorState copyWith({
    EditMode? mode,
    String? documentId,
    String? documentName,
    String? folderId,
    List<EditPage>? pages,
    int? pageIndex,
    bool? comparing,
    bool? saving,
    CropCorners? cropCorners,
    String? message,
    bool? detecting,
    CropCorners? detected,
    bool clearMessage = false,
  }) =>
      EditorState(
        mode: mode ?? this.mode,
        documentId: documentId ?? this.documentId,
        documentName: documentName ?? this.documentName,
        folderId: folderId ?? this.folderId,
        pages: pages ?? this.pages,
        pageIndex: pageIndex ?? this.pageIndex,
        comparing: comparing ?? this.comparing,
        saving: saving ?? this.saving,
        cropCorners: cropCorners ?? this.cropCorners,
        message: clearMessage ? null : (message ?? this.message),
        detecting: detecting ?? this.detecting,
        detected: detected ?? this.detected,
      );
}

/// Controls page preview, filters, rotation, crop and saving.
class EditorController extends Notifier<EditorState> {
  static const List<Offset> fullCorners = [Offset(0, 0), Offset(1, 0), Offset(1, 1), Offset(0, 1)];

  int _nextUid = 0;
  int _previewCounter = 0;
  Map<int, EditPage> _initial = {};

  @override
  EditorState build() => const EditorState();

  // ---- starting a session -------------------------------------------------

  /// New pages for a new document.
  void startNew(List<PageDraft> drafts, {String? folderId}) {
    _begin(EditMode.newDocument, drafts.map(_fromDraft).toList(), folderId: folderId);
  }

  /// New pages to add to [documentId].
  void startAdd(String documentId, List<PageDraft> drafts) {
    _begin(EditMode.addToDocument, drafts.map(_fromDraft).toList(), documentId: documentId);
  }

  /// Edit the saved pages of [document], opening page [index].
  void startEdit(Document document, {int index = 0}) {
    final pages = [
      for (final page in document.pages)
        EditPage(
          uid: _nextUid++,
          sourcePath: page.originalPath,
          pageId: page.id,
          filter: page.filter,
          filterAmount: page.filterAmount,
          rotation: page.rotation,
          crop: page.crop,
        ),
    ];
    _begin(EditMode.editDocument, pages, documentId: document.id, name: document.name, index: index);
  }

  /// Adds more new pages (from another scan or import) to the open session.
  void appendDrafts(List<PageDraft> drafts) {
    final added = drafts.map(_fromDraft).toList();
    state = state.copyWith(pages: [...state.pages, ...added], pageIndex: state.pages.length);
    _ensurePreview(state.pageIndex);
  }

  /// Replaces the open (new) page by freshly scanned pages ("Retake").
  void replaceCurrent(List<PageDraft> drafts) {
    final at = state.pageIndex;
    final pages = [...state.pages]..removeAt(at);
    pages.insertAll(at, drafts.map(_fromDraft));
    state = state.copyWith(pages: pages);
    _ensurePreview(at);
  }

  EditPage _fromDraft(PageDraft d) => EditPage(uid: _nextUid++, sourcePath: d.sourcePath, filter: d.filter, filterAmount: d.filterAmount, rotation: d.rotation, crop: d.crop);

  void _begin(EditMode mode, List<EditPage> pages, {String? documentId, String? name, String? folderId, int index = 0}) {
    _initial = {for (final pg in pages) pg.uid: pg};
    state = EditorState(
      mode: mode,
      documentId: documentId,
      documentName: name,
      folderId: folderId,
      pages: pages,
      pageIndex: index.clamp(0, pages.isEmpty ? 0 : pages.length - 1),
    );
    _ensurePreview(state.pageIndex);
  }

  // ---- navigation / simple edits -------------------------------------------

  void goTo(int index) {
    if (state.pages.isEmpty) return;
    state = state.copyWith(pageIndex: index.clamp(0, state.pageCount - 1));
    _ensurePreview(state.pageIndex);
  }

  void nextPage() => goTo(state.pageIndex + 1);

  void previousPage() => goTo(state.pageIndex - 1);

  void setComparing(bool v) => state = state.copyWith(comparing: v);

  void setName(String name) => state = state.copyWith(documentName: name);

  void clearMessage() => state = state.copyWith(clearMessage: true);

  void _replaceCurrent(EditPage Function(EditPage) change) {
    final i = state.pageIndex;
    final pages = [...state.pages];
    pages[i] = change(pages[i]);
    state = state.copyWith(pages: pages);
  }

  /// Chooses a filter; it starts at the strength the user used last for it.
  void setFilter(PageFilter f) {
    final amount = ref.read(currentSettingsProvider).amountFor(f);
    _replaceCurrent((pg) => pg.copyWith(filter: f, filterAmount: amount));
  }

  /// Moves the strength slider (the preview follows at once).
  void setFilterAmount(int amount) => _replaceCurrent((pg) => pg.copyWith(filterAmount: amount.clamp(0, 100)));

  /// Call when the slider is released: remembers the value for next time.
  void commitFilterAmount() {
    final page = state.current;
    if (page == null || page.filter == PageFilter.original) return;
    ref.read(settingsActionsProvider).setFilterAmount(page.filter, page.filterAmount);
  }

  /// Puts the strength back to the standard value (and remembers that).
  void resetFilterAmount() {
    setFilterAmount(defaultFilterAmount);
    commitFilterAmount();
  }

  /// Turns the page 90 degrees clockwise (the crop turns with it).
  void rotate() {
    _replaceCurrent((pg) => pg.copyWith(rotation: (pg.rotation + 90) % 360, crop: pg.crop.rotatedClockwise(), clearPreview: true));
    // Corners being dragged on the crop screen turn with the page.
    final c = state.cropCorners;
    Offset turn(Offset o) => Offset(1 - o.dy, o.dx);
    state = state.copyWith(cropCorners: [turn(c[3]), turn(c[0]), turn(c[1]), turn(c[2])]);
    _ensurePreview(state.pageIndex);
  }

  /// Removes the current page from the session (new pages) or the document.
  Future<void> deletePage() async {
    final page = state.current;
    if (page == null) return;
    if (page.pageId != null) {
      final r = await ref.read(deletePageProvider)(page.pageId!);
      if (r.isErr) {
        state = state.copyWith(message: r.failureOrNull!.message);
        return;
      }
    }
    final pages = [...state.pages]..removeAt(state.pageIndex);
    state = state.copyWith(pages: pages, pageIndex: state.pageIndex.clamp(0, pages.isEmpty ? 0 : pages.length - 1));
    if (pages.isNotEmpty) _ensurePreview(state.pageIndex);
  }

  // ---- crop ------------------------------------------------------------------

  /// Call before opening the crop screen.
  void beginCrop() {
    final crop = state.current?.crop ?? CropQuad.full;
    state = state.copyWith(cropCorners: [for (final pt in crop.points) Offset(pt.x, pt.y)]);
    _ensurePreview(state.pageIndex);
  }

  void moveCorner(int index, Offset normalized) {
    final next = [...state.cropCorners];
    next[index] = Offset(normalized.dx.clamp(0.0, 1.0), normalized.dy.clamp(0.0, 1.0));
    state = state.copyWith(cropCorners: next);
  }

  /// Looks for the paper edges on the rotated page and moves the corners there.
  Future<void> autoDetect() async {
    final path = state.current?.rotatedPath;
    if (path == null || state.detecting) return;
    state = state.copyWith(detecting: true);
    final result = await ref.read(imageProcessorProvider).detectDocument(path);
    final quad = result.valueOrNull;
    if (quad == null) {
      state = state.copyWith(detecting: false, message: result.failureOrNull?.message ?? AppStrings.edgesNotFound);
      return;
    }
    final corners = [for (final pt in quad.points) Offset(pt.x, pt.y)];
    state = state.copyWith(detecting: false, cropCorners: corners, detected: corners);
  }

  void fullPage() => state = state.copyWith(cropCorners: fullCorners);

  /// Saves the dragged corners as the page crop and rebuilds the preview.
  void applyCrop() {
    final c = state.cropCorners;
    final quad = CropQuad(
      topLeft: NormalizedPoint(c[0].dx, c[0].dy),
      topRight: NormalizedPoint(c[1].dx, c[1].dy),
      bottomRight: NormalizedPoint(c[2].dx, c[2].dy),
      bottomLeft: NormalizedPoint(c[3].dx, c[3].dy),
    );
    _replaceCurrent((pg) => pg.copyWith(crop: quad, croppedPath: pg.rotatedPath));
    _ensurePreview(state.pageIndex, cropOnly: true);
  }

  // ---- previews --------------------------------------------------------------

  /// Builds the preview files of a page if they are missing.
  Future<void> _ensurePreview(int index, {bool cropOnly = false}) async {
    if (index >= state.pages.length) return;
    final page = state.pages[index];
    if (page.previewReady && !cropOnly) return;

    final dirResult = await ref.read(storageServiceProvider).exportsDir();
    final dir = dirResult.valueOrNull;
    if (dir == null) return;
    final processor = ref.read(imageProcessorProvider);
    final stamp = ++_previewCounter;

    var rotated = page.rotatedPath;
    if (rotated == null) {
      rotated = p.join(dir, 'edit_${page.uid}_${stamp}_r.jpg');
      final r = await processor.process(
        originalPath: page.sourcePath,
        outputPath: rotated,
        filter: PageFilter.original,
        rotation: page.rotation,
        crop: CropQuad.full,
        quality: 85,
      );
      if (r.isErr) return _previewFailed(r.failureOrNull!);
    }

    var cropped = rotated;
    if (!page.crop.isFull) {
      cropped = p.join(dir, 'edit_${page.uid}_${stamp}_c.jpg');
      final r = await processor.process(
        originalPath: rotated,
        outputPath: cropped,
        filter: PageFilter.original,
        rotation: 0,
        crop: page.crop,
        quality: 85,
      );
      if (r.isErr) return _previewFailed(r.failureOrNull!);
    }

    // Use the result only if the page was not edited again meanwhile.
    final at = state.pages.indexWhere((pg) => pg.uid == page.uid);
    if (at < 0) return;
    final latest = state.pages[at];
    if (latest.rotation != page.rotation) return;
    final pages = [...state.pages];
    pages[at] = latest.copyWith(
      rotatedPath: rotated,
      croppedPath: latest.crop == page.crop ? cropped : null,
    );
    state = state.copyWith(pages: pages);
    if (latest.crop != page.crop) _ensurePreview(at, cropOnly: true);
  }

  void _previewFailed(Failure f) => state = state.copyWith(message: f.message);

  // ---- saving ----------------------------------------------------------------

  /// Saves the session. Returns the id of the document to open, or null on failure
  /// (the message is then in [EditorState.message]).
  Future<String?> save() async {
    if (state.saving || state.pages.isEmpty) return null;
    state = state.copyWith(saving: true, clearMessage: true);
    final Result<String> result = switch (state.mode) {
      EditMode.newDocument => await _saveNew(),
      EditMode.addToDocument => await _saveAdd(),
      EditMode.editDocument => await _saveEdits(),
    };
    final id = result.valueOrNull;
    state = state.copyWith(saving: false, message: result.failureOrNull?.message);
    return id;
  }

  Future<Result<String>> _saveNew() async {
    final r = await ref.read(saveDocumentProvider)(
      pages: [for (final pg in state.pages) pg.toDraft()],
      name: state.documentName,
      folderId: state.folderId,
    );
    return r.map((doc) => doc.id);
  }

  Future<Result<String>> _saveAdd() async {
    final id = state.documentId!;
    final r = await ref.read(addPageProvider)(id, [for (final pg in state.pages) pg.toDraft()]);
    return r.map((_) => id);
  }

  Future<Result<String>> _saveEdits() async {
    final id = state.documentId!;
    final repo = ref.read(documentRepositoryProvider);
    for (final pg in state.pages) {
      final before = _initial[pg.uid];
      final changed = before == null || before.filter != pg.filter || before.filterAmount != pg.filterAmount || before.rotation != pg.rotation || before.crop != pg.crop;
      if (!changed || pg.pageId == null) continue;
      final loaded = await repo.getPage(pg.pageId!);
      final saved = loaded.valueOrNull;
      if (saved == null) return Result.err(loaded.failureOrNull!);
      final r = await ref.read(reprocessPageProvider)(saved.copyWith(filter: pg.filter, filterAmount: pg.filterAmount, rotation: pg.rotation, crop: pg.crop));
      if (r.isErr) return Result.err(r.failureOrNull!);
    }
    // Processed and thumbnail files keep their names, so drop cached pictures.
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    return Result.ok(id);
  }
}

final editorControllerProvider = NotifierProvider<EditorController, EditorState>(EditorController.new);
