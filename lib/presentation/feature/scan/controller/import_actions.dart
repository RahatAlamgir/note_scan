import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers/usecase_providers.dart';
import '../../../../core/app_routes.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/utils/cancel_token.dart';
import '../../../../domain/entities/page_draft.dart';
import '../../../core/busy_controller.dart';
import '../../../core/feedback.dart';
import '../../editor/controller/editor_controller.dart';

/// Where freshly scanned or imported pages should go.
class ScanTarget {
  const ScanTarget({this.documentId, this.append = false, this.retake = false});

  /// Add the pages to this saved document.
  final String? documentId;

  /// Add the pages to the ones open in the editor.
  final bool append;

  /// Replace the page open in the editor.
  final bool retake;
}

/// Shared by every place that brings pages into the app (scanner, gallery, files).
abstract final class ImportActions {
  /// Hands [drafts] to the editor. [fromScanScreen] is true when the caller is
  /// the scan screen (it is replaced by the editor, or closed).
  static void deliver(
    BuildContext context,
    WidgetRef ref,
    List<PageDraft> drafts,
    ScanTarget target, {
    bool fromScanScreen = false,
  }) {
    final editor = ref.read(editorControllerProvider.notifier);
    if (target.retake) {
      editor.replaceCurrent(drafts);
      context.pop();
    } else if (target.append) {
      editor.appendDrafts(drafts);
      context.pop();
    } else {
      target.documentId == null
          ? editor.startNew(drafts)
          : editor.startAdd(target.documentId!, drafts);
      fromScanScreen
          ? context.pushReplacement(AppRoutes.editor)
          : context.push(AppRoutes.editor);
    }
  }

  /// Picks photos from the gallery and opens them in the editor.
  static Future<void> importImages(
    BuildContext context,
    WidgetRef ref, {
    ScanTarget target = const ScanTarget(),
    bool fromScanScreen = false,
  }) async {
    final result = await ref.read(importImagesProvider)();
    if (!context.mounted || !Notice.check(context, result)) return;
    final drafts = result.valueOrNull ?? const [];
    if (drafts.isEmpty) return;
    deliver(context, ref, drafts, target, fromScanScreen: fromScanScreen);
  }

  /// Picks a PDF, Word or PowerPoint file and opens it (Word / PowerPoint: reader, PDF: editor).
  static Future<void> importFile(BuildContext context, WidgetRef ref) async {
    final picked = await ref.read(importFileProvider).pick();
    if (!context.mounted || !Notice.check(context, picked)) return;
    final path = picked.valueOrNull;
    if (path == null) return;
    await _openFile(context, ref, path);
  }

  /// A file that another app handed over ("Open with" / "Share to"): a PDF
  /// opens in the viewer, a Word or PowerPoint file is drawn, saved and opened in the viewer.
  static Future<void> openIncoming(BuildContext context, WidgetRef ref, String path) async {
    if (path.toLowerCase().endsWith('.pdf')) {
      await context.push(AppRoutes.viewerPath(file: path));
      return;
    }
    await _openFile(context, ref, path);
  }

  /// Draws the pages behind a blocking "please wait" box with Cancel, then
  /// shows them (Word: saved and read in the viewer; PDF: editor).
  static Future<void> _openFile(BuildContext context, WidgetRef ref, String path) async {
    final busy = ref.read(busyProvider.notifier);
    final token = CancelToken();
    busy.show(AppStrings.importingFile, onCancel: token.cancel);
    final Future<void> Function() next;
    try {
      final result = await ref.read(importFileProvider).fromPath(path, cancel: token);
      if (token.isCancelled || !context.mounted) return;
      if (!Notice.check(context, result)) return;
      final file = result.valueOrNull;
      if (file == null || file.pages.isEmpty) return;
      if (file.openAsReader) {
        // A Word file is only read: save it as a document and open the reader.
        final saved = await ref.read(saveDocumentProvider)(pages: file.pages, name: file.name);
        if (token.isCancelled || !context.mounted || !Notice.check(context, saved)) return;
        next = () => context.push(AppRoutes.viewerPath(documentId: saved.valueOrNull!.id));
      } else {
        next = () async => deliver(context, ref, file.pages, const ScanTarget());
      }
    } finally {
      busy.hide();
    }
    await next();
  }
}
