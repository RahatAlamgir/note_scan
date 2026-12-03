/// Route paths used by go_router.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String home = '/home';
  static const String files = '/files';
  static const String tools = '/tools';
  static const String me = '/me';

  static const String scan = '/scan';
  static const String editor = '/editor';
  static const String crop = '/crop';
  static const String document = '/document/:id';
  static const String export = '/export';
  static const String viewer = '/viewer';

  /// Concrete path for a document route.
  static String documentPath(String id) => '/document/$id';
}
