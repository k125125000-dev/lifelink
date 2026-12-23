import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/data/demo_qr_token.dart';

void main() {
  test('Demo QR token is HMAC-signed and expires after ten minutes', () {
    final issuedAt = DateTime.utc(2026);
    final token = DemoQrToken.issue(
      requestId: 'sample-request',
      now: issuedAt,
      random: Random(7),
    );

    expect(token.verify(now: issuedAt.add(const Duration(minutes: 9))), isTrue);
    expect(
      token.verify(now: issuedAt.add(const Duration(minutes: 10))),
      isFalse,
    );
    expect(
      token.verify(now: issuedAt, expectedRequestId: 'other-request'),
      isFalse,
    );
    expect(
      DemoQrToken(
        requestId: token.requestId,
        value: '${token.value}tampered',
        issuedAt: token.issuedAt,
      ).verify(now: issuedAt),
      isFalse,
    );
    final cached = DemoQrToken.fromMap(token.toMap());
    expect(cached?.value, token.value);
    expect(cached?.verify(now: issuedAt), isTrue);
  });
}
