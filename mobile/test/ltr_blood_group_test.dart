import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/core/text/bidi.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:material_ui/material_ui.dart';

/// FR-GEN-001: blood groups stay left-to-right in the Urdu (RTL) layout.
void main() {
  Future<RenderParagraph> pumpRtl(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    );
    return tester.renderObject<RenderParagraph>(find.byType(RichText).last);
  }

  double leftOf(RenderParagraph paragraph, String character) {
    final start = paragraph.text.toPlainText().indexOf(character);
    return paragraph
        .getBoxesForSelection(
          TextSelection(baseOffset: start, extentOffset: start + 1),
        )
        .single
        .left;
  }

  test('FR-GEN-001 ltrIsolate wraps values but not Urdu fallbacks', () {
    expect(ltrIsolate('A+'), '\u2066A+\u2069');
    expect(ltrIsolate(''), '');
    expect(ltrIsolate('درج نہیں'), 'درج نہیں');
  });

  testWidgets('FR-GEN-001 control: unprotected A+ is reordered in RTL', (
    tester,
  ) async {
    final paragraph = await pumpRtl(tester, const Text('A+'));
    expect(leftOf(paragraph, '+'), lessThan(leftOf(paragraph, 'A')));
  });

  testWidgets('FR-GEN-001 isolated A+ shows as A+ inside Urdu text', (
    tester,
  ) async {
    final paragraph = await pumpRtl(
      tester,
      Text('بلڈ گروپ ${ltrIsolate('A+')}'),
    );
    expect(leftOf(paragraph, 'A'), lessThan(leftOf(paragraph, '+')));
  });

  testWidgets('FR-GEN-001 blood group chip shows A+ in RTL', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Center(child: LLBloodGroupChip(group: 'A+')),
          ),
        ),
      ),
    );
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text(ltrIsolate('A+')),
        matching: find.byType(RichText),
      ),
    );
    expect(leftOf(paragraph, 'A'), lessThan(leftOf(paragraph, '+')));
  });
}
