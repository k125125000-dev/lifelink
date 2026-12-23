import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/core/api/lifelink_api.dart';

void main() {
  test(
    'F0 mock follows OpenAPI response contracts and labels sample data',
    () async {
      const api = MockLifeLinkApi();
      expect((await api.getHealth()).status, 'ok');
      final summary = await api.getPublicSummary();
      expect(summary.sampleData, isTrue);
      expect(summary.registeredDonors, isNull);
    },
  );
}
