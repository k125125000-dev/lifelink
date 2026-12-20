abstract final class LLRoutePaths {
  static const root = '/';
  static const splash = '/splash';
  static const catalogue = '/debug/catalogue';
  static const requestPattern = '/request/:id';
  static const donorJourneyPattern = '/donor/:screenId';
  static String request(String id) => '/request/${Uri.encodeComponent(id)}';
  static String donorJourney(String screenId) => '/donor/$screenId';
}

abstract final class LLRouteNames {
  static const splash = 'splash';
  static const catalogue = 'debug-catalogue';
  static const request = 'request';
  static const donorJourney = 'donor-journey';
}
