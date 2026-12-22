abstract final class LLRoutePaths {
  static const root = '/';
  static const splash = '/splash';
  static const catalogue = '/debug/catalogue';
  static const srsErrorPattern = '/error/:code';
  static const requestPattern = '/request/:id';
  static const donorJourneyPattern = '/donor/:screenId';
  static const mobileScreenPattern = '/screen/:screenId';
  static String srsError(String code) =>
      '/error/${Uri.encodeComponent(code.toUpperCase())}';
  static String request(String id) => '/request/${Uri.encodeComponent(id)}';
  static String donorJourney(String screenId) => '/donor/$screenId';
  static String mobileScreen(String screenId) => '/screen/$screenId';
}

abstract final class LLRouteNames {
  static const splash = 'splash';
  static const catalogue = 'debug-catalogue';
  static const request = 'request';
  static const donorJourney = 'donor-journey';
}
