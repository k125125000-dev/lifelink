import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Locally signed Demo-only check-in token. The embedded key is not a Live key.
class DemoQrToken {
  const DemoQrToken({
    required this.requestId,
    required this.value,
    required this.issuedAt,
  });

  factory DemoQrToken.issue({
    required String requestId,
    DateTime? now,
    Random? random,
  }) {
    final issuedAt = (now ?? DateTime.now()).toUtc();
    final nonceSource = random ?? Random.secure();
    final nonce = List<int>.generate(16, (_) => nonceSource.nextInt(256));
    final payload = base64Url
        .encode(
          utf8.encode(
            jsonEncode({
              'requestId': requestId,
              'issuedAtMs': issuedAt.millisecondsSinceEpoch,
              'nonce': base64Url.encode(nonce).replaceAll('=', ''),
            }),
          ),
        )
        .replaceAll('=', '');
    final signature = _signature(payload);
    return DemoQrToken(
      requestId: requestId,
      value: '$payload.$signature',
      issuedAt: issuedAt,
    );
  }

  static const validity = Duration(minutes: 10);
  static const _demoKey = 'lifelink-demo-qr-key-not-for-live-use';

  final String requestId;
  final String value;
  final DateTime issuedAt;

  DateTime get expiresAt => issuedAt.add(validity);

  bool verify({DateTime? now, String? expectedRequestId}) {
    if (requestId.isEmpty ||
        (expectedRequestId != null && requestId != expectedRequestId)) {
      return false;
    }
    final parts = value.split('.');
    if (parts.length != 2) return false;
    final expectedSignature = _signature(parts.first);
    if (!_constantTimeEquals(parts.last, expectedSignature)) return false;
    try {
      final decoded = utf8.decode(
        base64Url.decode(base64Url.normalize(parts.first)),
      );
      final payload = jsonDecode(decoded);
      if (payload is! Map) return false;
      if (payload['requestId'] != requestId) return false;
      if (payload['issuedAtMs'] != issuedAt.millisecondsSinceEpoch) {
        return false;
      }
    } on Object {
      return false;
    }
    final clock = (now ?? DateTime.now()).toUtc();
    return !clock.isBefore(issuedAt) && clock.isBefore(expiresAt);
  }

  Map<String, Object?> toMap({bool used = false}) => {
    'requestId': requestId,
    'token': value,
    'issuedAt': issuedAt.toIso8601String(),
    'used': used,
  };

  static DemoQrToken? fromMap(Map<String, Object?> map) {
    final requestId = map['requestId'];
    final token = map['token'];
    final issuedAt = DateTime.tryParse(map['issuedAt'] as String? ?? '');
    if (requestId is! String || token is! String || issuedAt == null) {
      return null;
    }
    return DemoQrToken(
      requestId: requestId,
      value: token,
      issuedAt: issuedAt.toUtc(),
    );
  }

  static String _signature(String payload) => base64Url
      .encode(
        Hmac(sha256, utf8.encode(_demoKey)).convert(utf8.encode(payload)).bytes,
      )
      .replaceAll('=', '');

  static bool _constantTimeEquals(String left, String right) {
    if (left.length != right.length) return false;
    var difference = 0;
    for (var index = 0; index < left.length; index++) {
      difference |= left.codeUnitAt(index) ^ right.codeUnitAt(index);
    }
    return difference == 0;
  }
}
