/// Route paths used by go_router.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String home = '/home';
  static const String files = '/files';
  static const String tools = '/tools';
  static const String settings = '/settings';

  static const String scan = '/scan';
  static const String editor = '/editor';
  static const String crop = '/crop';
  static const String document = '/document/:id';
  static const String viewer = '/viewer';

  /// Scan route. [documentId] adds the pages to that document; [append] adds
  /// them to the pages open in the editor; [retake] replaces the open page.
  static String scanPath({String? documentId, bool append = false, bool retake = false}) {
    final query = <String, String>{
      'doc': ?documentId,
      if (append) 'append': '1',
      if (retake) 'retake': '1',
    };
    return query.isEmpty ? scan : Uri(path: scan, queryParameters: query).toString();
  }

  /// PDF viewer route: [file] is a PDF on the device, [documentId] opens the
  /// PDF of a saved document.
  static String viewerPath({String? file, String? documentId}) {
    final query = <String, String>{'file': ?file, 'doc': ?documentId};
    return query.isEmpty ? viewer : Uri(path: viewer, queryParameters: query).toString();
  }

  /// Concrete path for a document route.
  static String documentPath(String id) => '/document/$id';
}
