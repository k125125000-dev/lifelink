import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('push card variants show explicit sample context and tap', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              LLPushNotificationCard(
                kind: LLPushCardKind.urgentRequest,
                categoryLabel: 'Urgent request · sample',
                title: 'A sample request',
                body: 'No push is sent from this preview.',
                timestamp: '2m',
                unread: true,
                onTap: () => tapped = true,
              ),
              const LLPushNotificationCard(
                kind: LLPushCardKind.responseAccepted,
                categoryLabel: 'Response update · sample',
                title: 'Response recorded',
                body: 'The blood bank confirms next steps.',
                timestamp: '10m',
              ),
              const LLPushNotificationCard(
                kind: LLPushCardKind.centreUpdate,
                categoryLabel: 'Centre update · sample',
                title: 'Centre changed',
                body: 'Check details before travelling.',
                timestamp: '1h',
              ),
              const LLPushNotificationCard(
                kind: LLPushCardKind.safetyNotice,
                categoryLabel: 'Safety notice · sample',
                title: 'Privacy reminder',
                body: 'Phone numbers are not revealed.',
                timestamp: '1d',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('LifeLink · Demo'), findsNWidgets(4));
    expect(find.text('A sample request'), findsOneWidget);
    await tester.tap(find.text('A sample request'));
    expect(tapped, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('push cards reflow in RTL at large text size', (tester) async {
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: ListView(
              children: const [
                LLPushNotificationCard(
                  kind: LLPushCardKind.urgentRequest,
                  categoryLabel: 'درخواست فوری · نمونہ',
                  title: 'قریب میں ایک نمونہ درخواست ہے',
                  body: 'جواب دینے سے پہلے تفصیلات دیکھیں۔',
                  timestamp: '۲ منٹ',
                  unread: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('قریب میں ایک نمونہ درخواست ہے'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
