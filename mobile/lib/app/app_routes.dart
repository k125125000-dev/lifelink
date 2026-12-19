abstract final class LLRouteNames {
  static const catalogue = 'catalogue';
  static const home = 'home';
  static const activity = 'activity';
  static const needBlood = 'needBlood';
  static const inbox = 'inbox';
  static const profile = 'profile';
  static const request = 'request';
}

abstract final class LLRoutePaths {
  static const root = '/';
  static const catalogue = '/catalogue';
  static const home = '/home';
  static const activity = '/activity';
  static const needBlood = '/need-blood';
  static const inbox = '/inbox';
  static const profile = '/profile';
  static const requestPattern = '/request/:id';
  static String request(String id) => '/request/${Uri.encodeComponent(id)}';
}

/// Small typed route value for deep links; feature guards are installed by the
/// owning auth/request phase rather than faked in the foundation.
class RequestRoute {
  const RequestRoute(this.id);
  final String id;
  String get location => LLRoutePaths.request(id);
}

enum LLAppRole { donor, requester, staff, admin }

class LLRouteAccess {
  const LLRouteAccess({required this.authenticated, this.roles = const {}});
  final bool authenticated;
  final Set<LLAppRole> roles;

  String? redirect({required bool requiresAuth, Set<LLAppRole> allowedRoles = const {}}) {
    if (requiresAuth && !authenticated) return LLRoutePaths.catalogue;
    if (allowedRoles.isNotEmpty && roles.intersection(allowedRoles).isEmpty) return LLRoutePaths.home;
    return null;
  }
}
