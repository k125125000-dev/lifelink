import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/core/text/bidi.dart';

void main() {
  group('isolateValueRuns', () {
    test('pins a time next to Urdu so it cannot be re-ordered', () {
      final result = isolateValueRuns('وقت 9:00 AM پر');
      expect(result.contains('\u20669:00 AM\u2069'), isTrue);
    });

    test('pins digits and latin notes inside Urdu sample copy', () {
      final result = isolateValueRuns('نمونہ درخواست · A+ · 2 یونٹ');
      // FR-GEN-018: the separators now travel inside the isolate.
      expect(result.contains('\u2066A+ · 2\u2069'), isTrue);
    });

    test('leaves pure English copy untouched', () {
      expect(isolateValueRuns('9:00 AM'), '9:00 AM');
      expect(isolateValueRuns('Sample donor alert'), 'Sample donor alert');
    });

    test('leaves pure Urdu copy untouched', () {
      const urdu = 'کوئی فوری پیغام نہیں';
      expect(isolateValueRuns(urdu), urdu);
    });

    test('ltrIsolate still wraps a bare value once', () {
      expect(ltrIsolate('A+'), '\u2066A+\u2069');
      expect(ltrIsolate(''), '');
    });
  });
}
