/// Every user-visible text. Add new strings here, never inline in widgets.
abstract final class AppStrings {
  static const String appName = 'NoteScan';
  static const String tagline = 'Scan. Organise. Share.';
  static const String privacyFooter = 'Everything stays on your device';

  // ---- Common ----
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String rename = 'Rename';
  static const String share = 'Share';
  static const String export = 'Export';
  static const String add = 'Add';
  static const String edit = 'Edit';
  static const String done = 'Done';
  static const String reset = 'Reset';
  static const String retry = 'Retry';
  static const String cameraBlocked =
      'Camera access is turned off. Open your phone Settings > Apps > NoteScan > Permissions > Camera and allow it, or import from your gallery instead.';
  static const String cameraNeeded = 'NoteScan needs the camera to scan pages. Tap Retry and allow it, or import from your gallery instead.';
  static const String cameraFailed = 'The camera could not start.';
  static const String cameraMissing = 'This phone has no camera.';
  static const String photoFailed = 'The photo could not be taken. Try again.';
  static const String pointAtPage = 'Point the camera at a page';
  static const String flashOn = 'Flash on';
  static const String imageQualityHd = 'Image quality HD';
  static const String imageQualitySd = 'Image quality SD';
  static const String soon = 'SOON';
  static const String searchHint = 'Search documents';
  static const String viewAll = 'View all';
  static const String recents = 'Recents';
  static const String more = 'More options';
  static const String back = 'Back';
  static String pages(int n) => n == 1 ? '1 page' : '$n pages';

  // ---- Tabs ----
  static const String tabHome = 'Home';
  static const String tabFiles = 'Files';
  static const String tabTools = 'Tools';
  static const String tabSettings = 'Settings';

  // ---- Home / quick actions ----
  static const String smartScan = 'Smart Scan';
  static const String importImages = 'Import Images';
  static const String importFiles = 'Import Files';
  static const String extractText = 'Extract Text';
  static const String scanDocument = 'Scan a document';
  static const String importFromGallery = 'Import from gallery';
  static const String settings = 'Settings';

  // ---- Files ----
  static const String filesTitle = 'Files';
  static const String newFolder = 'New Folder';
  static const String allFiles = 'All';
  static const String sort = 'Sort';
  static const String gridView = 'Grid view';
  static const String listView = 'List view';
  static const String selectDocuments = 'Select documents';
  static const String cancelSelection = 'Cancel selection';
  static String filesCount(int n) => n == 1 ? '1 file' : '$n files';
  static String selectedCount(int n) => '$n selected';

  // ---- Tools ----
  static const String toolsTitle = 'Tools';
  static const String toolsScan = 'Scan';
  static const String toolsImport = 'Import';
  static const String toolsConvert = 'Convert';
  static const String idCards = 'ID Cards';
  static const String book = 'Book';
  static const String whiteboard = 'Whiteboard';
  static const String timestamp = 'Timestamp';
  static const String signature = 'Signature';
  static const String imagesToPdf = 'Images to PDF';
  static const String pdfToImages = 'PDF to Images';
  static const String compressPdf = 'Compress PDF';
  static const String toWord = 'To Word';

  // ---- Me / settings ----
  static const String settingsTitle = 'Settings';
  static const String appearance = 'Appearance';
  static const String themeLight = 'Light';
  static const String themeSystem = 'System';
  static const String themeDark = 'Dark';
  static const String defaultPageSize = 'Default page size';
  static const String exportQuality = 'Export quality';
  static const String manageDocuments = 'Manage documents';
  static const String storageUsed = 'Storage used';
  static String storageDetail(int documents, int pages) =>
      '$documents ${documents == 1 ? 'document' : 'documents'} · $pages ${pages == 1 ? 'page' : 'pages'} · stored on this device only';
  static const String aboutApp = 'About NoteScan';
  static const String version = 'v1.0.0';
  static const String privacy = 'Privacy';
  static const String privacyBody =
      'NoteScan works fully offline. Your scans stay on this phone. There are no accounts, no ads and no tracking. The camera is used only to scan pages, and files leave the phone only when you share or export them.';
  static const String previewEmpty = 'Preview empty state (temporary)';
  static const String qualityHigh = 'High';

  // ---- Scan ----
  static const String scan = 'Scan';
  static const String importFromGalleryInstead = 'Import from gallery instead';
  static const String documentDetected = 'Document detected';
  static const String complete = 'Complete';
  static const String modify = 'Modify';
  static const String capture = 'Capture';
  static const String closeCamera = 'Close camera';
  static const String flashOff = 'Flash off';
  static const String undoLastPage = 'Undo last page';

  // ---- Editor ----
  static const String editor = 'Editor';
  static const String retake = 'Retake';
  static const String rotate = 'Rotate';
  static const String crop = 'Crop';
  static const String compare = 'Compare';
  static const String previousPage = 'Previous page';
  static const String nextPage = 'Next page';
  static const String deletePage = 'Delete this page';
  static const String saveDocument = 'Save pages';
  static const String filterOriginal = 'Original';
  static const String filterLighten = 'Lighten';
  static const String filterEnhance = 'Enhance';
  static const String filterBw = 'B&W';
  static const String filterNoShadow = 'No shadow';
  static const String filterStrength = 'Strength';
  static const String filterStrengthReset = 'Reset strength';
  static String pageOf(int current, int total) => '$current/$total';

  // ---- Crop ----
  static const String autoDetect = 'Auto-detect';
  static const String fullPage = 'Full page';
  static const String edgesNotFound = 'Could not find the page edges. Drag the corners by hand.';
  static const String detecting = 'Looking for edges…';
  static const String applyCrop = 'Apply crop';

  // ---- Document ----
  static const String document = 'Document';
  static const String addPage = 'Add page';
  static String documentMeta(int pages, String size, String date) => '${AppStrings.pages(pages)} · $size · $date';

  // ---- Export ----
  static const String quality = 'Quality';
  static const String format = 'Format';
  static const String searchTools = 'Search tools';
  static const String pageSize = 'Page size';
  static const String pageSizeA4 = '210 × 297 mm';
  static const String pageSizeShort = 'A4';
  static const String pagesLabel = 'Pages';
  static const String allPages = 'All pages';
  static const String currentPage = 'Current';
  static const String customRange = 'Custom range';
  static const String saveToDevice = 'Save';
  static const String formatPdf = 'PDF';
  static const String formatPng = 'PNG';
  static const String formatJpg = 'JPG';
  static const String qualityLow = 'Low';
  static const String qualityMedium = 'Medium';
  static String qualityLabel(String level, int value) => '$level · $value%';
  static String exportSummary(int pages, String size) => '${AppStrings.pages(pages)} · ≈ $size';

  // ---- Viewer ----
  static const String viewer = 'PDF viewer';
  static const String viewAsPdf = 'View as PDF';
  static const String zoom = 'Zoom';
  static const String exportPdf = 'Export';
  static String pageXofY(int current, int total) => 'Page $current of $total';

  // ---- Dialogs and sheets ----
  static const String renameTitle = 'Rename';
  static const String documentName = 'Document name';
  static const String folderName = 'Folder name';
  static const String discardTitle = 'Discard pages?';
  static const String discardBody = 'The pages you scanned have not been saved and will be lost.';
  static const String discard = 'Discard';
  static const String importingFile = 'Opening file...';
  static const String editAndExport = 'Filters, pages & export';
  static const String nothingToEditTitle = 'Nothing to edit';
  static const String nothingToEditBody = 'Scan or import a page first, then edit it here.';
  static const String documentMissing ='This document no longer exists.';
  static const String moveEarlier = 'Move earlier';
  static const String moveLater = 'Move later';
  static const String fromPage = 'From page';
  static const String toPage = 'To page';
  static const String ok = 'OK';
  static const String savedToDevice = 'Saved to your device.';
  static String savedFiles(int n) => n == 1 ? 'Saved to your device.' : 'Saved $n files to your device.';
  static const String deleteTitle = 'Delete document?';
  static String deleteBody(String name, int pages) =>
      '“$name” and its ${AppStrings.pages(pages)} will be removed from this device. This can’t be undone.';
  static const String moveToFolder = 'Move to folder';
  static const String moveHere = 'Move here';
  static const String sortBy = 'Sort by';
  static const String sortNewest = 'Date modified (newest first)';
  static const String sortOldest = 'Date modified (oldest first)';
  static const String sortNameAz = 'Name A–Z';
  static const String sortPageCount = 'Page count';

  // ---- Empty and error states ----
  static const String noDocumentsTitle = 'No documents yet';
  static const String noDocumentsBody = 'Scan a page or import a photo and it will show up here.';
  static const String noResultsTitle = 'No results';
  static const String noResultsBody = 'Try a different name.';
  static const String errorTitle = 'Something went wrong';
  static const String exportFailed = 'Export failed. Check storage space.';
  static const String loading = 'Loading…';
}
