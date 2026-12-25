// TC-FR-GEN-018: values keep their separator inside the isolate.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/core/text/bidi.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('FR-GEN-018 blood groups under Urdu RTL', () {
    test('alone: A+ and O- keep their sign order', () {
      expect(bidiSegment('A+', separator: ''), '\u2066A+\u2069');
      expect(bidiSegment('O-', separator: ''), '\u2066O-\u2069');
    });

    test('in a sentence: the group is isolated without a stray dot', () {
      const urdu = 'قریبی ہسپتال میں A+ درکار ہے';
      final text = isolateValueRuns(urdu);
      expect(text.contains('\u2066A+\u2069'), isTrue);
      expect(text.contains('\u2069 ·'), isFalse);
      expect(text.contains('+A'), isFalse);
    });

    test('in a list: separators stay inside one isolate', () {
      const urdu = 'گروپ O- · A+ · B+ دستیاب';
      final text = isolateValueRuns(urdu);
      expect(text.contains('\u2066O- · A+ · B+\u2069'), isTrue);
      expect(text.contains('\u2069 ·'), isFalse);
    });

    test('trailing separator is not swallowed', () {
      const urdu = 'گروپ A+ · ختم';
      final text = isolateValueRuns(urdu);
      expect(text.contains('\u2066A+\u2069'), isTrue);
      expect(text.contains('A+ · \u2069'), isFalse);
    });

    test('segment keeps the separator with the value', () {
      final text = '${bidiSegment('O-')}verified';
      expect(text.startsWith('\u2066O- ·\u2069'), isTrue);
      expect(text.contains('\u2069 ·'), isFalse);
    });

    test('units and codes are isolated the same way', () {
      expect(bidiSegment('2 units'), '\u20662 units ·\u2069');
      expect(
        bidiSegment('+92 300 1234567'),
        '\u2066+92 300 1234567 ·\u2069',
      );
    });
  });

  testWidgets('Given Urdu RTL, groups read A+ / O- with no stray dot', (
    tester,
  ) async {
    final strings = <String>[
      bidiSegment('A+', separator: ''),
      isolateValueRuns('اس مریض کو O- درکار ہے'),
      isolateValueRuns('گروپ O- · A+ · B+ دستیاب'),
      '${bidiSegment('A+')}تصدیق شدہ',
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final value in strings) Text(value)],
          ),
        ),
      ),
    );
    expect(find.byType(Text), findsNWidgets(strings.length));
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      final data = text.data ?? '';
      expect(data.contains('\u2069 ·'), isFalse, reason: data);
      expect(data.contains('\u2066+A'), isFalse, reason: data);
    }
    expect(tester.takeException(), isNull);
  });
}
