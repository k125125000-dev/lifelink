abstract final class LLRoutePaths {
  static const root = '/';
  static const splash = '/splash';
  static const catalogue = '/debug/catalogue';
  static const requestPattern = '/request/:id';
  static String request(String id) => '/request/${Uri.encodeComponent(id)}';
}

abstract final class LLRouteNames {
  static const splash = 'splash';
  static const catalogue = 'debug-catalogue';
  static const request = 'request';
}
