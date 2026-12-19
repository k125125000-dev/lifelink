import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/app/app_routes.dart';

void main() {
  test('request route encodes IDs and access policy redirects unauthorized routes', () {
    expect(const RequestRoute('abc/123').location, '/request/abc%2F123');
    expect(const LLRouteAccess(authenticated: false).redirect(requiresAuth: true), LLRoutePaths.catalogue);
    expect(const LLRouteAccess(authenticated: true, roles: {LLAppRole.donor}).redirect(requiresAuth: true, allowedRoles: {LLAppRole.admin}), LLRoutePaths.home);
  });

  testWidgets('shell navigation changes branch and exposes five destinations', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: LLRoutePaths.home));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsWidgets);
    await tester.tap(find.text('Activity').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Activity'), findsWidgets);
    expect(find.text('Need blood'), findsWidgets);
    expect(find.text('Inbox'), findsWidgets);
    expect(find.text('Profile'), findsWidgets);
  });
}
