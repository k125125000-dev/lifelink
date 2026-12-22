import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/general/general_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('G-16 keeps location consents separate and local', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/screen/G-16'));
    await pumpBounded(tester);

    await tester.ensureVisible(find.text('Approximate area for matching'));
    await tester.tap(find.text('Approximate area for matching'));
    await pumpBounded(tester);
    await tester.ensureVisible(
      find.text('Precise live location during an accepted request'),
    );
    final store = DemoStoreScope.of(tester.element(find.byType(GeneralScreen)));
    expect(store.boolValue('approximateLocation'), isTrue);
    expect(store.boolValue('liveLocationConsent'), isFalse);
    expect(find.textContaining('does not access GPS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('G-17 searches offline sample FAQs without medical advice', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/screen/G-17'));
    await pumpBounded(tester);
    final search = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.labelText == 'Search help',
    );
    await tester.enterText(search, 'location');
    await pumpBounded(tester);
    expect(find.text('Does Demo use my location?'), findsOneWidget);
    await tester.tap(find.text('Does Demo use my location?'));
    await pumpBounded(tester);
    expect(find.textContaining('No GPS is read in Demo.'), findsOneWidget);
    expect(find.textContaining('No verified emergency number'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final language in ['en', 'ur']) {
    testWidgets('G-17 battery guidance is searchable in $language at 200%', (
      tester,
    ) async {
      disableMotionForTest();
      SharedPreferences.setMockInitialValues({
        DemoStore.storageKey: jsonEncode({
          'language': language,
          'theme': 'dark',
        }),
      });
      tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
      );
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const LifeLinkApp(initialLocation: '/screen/G-17'),
      );
      await pumpBounded(tester);

      final searchLabel = language == 'ur' ? 'مدد تلاش کریں' : 'Search help';
      final search = find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == searchLabel,
      );
      await tester.enterText(search, language == 'ur' ? 'بیٹری' : 'battery');
      await pumpBounded(tester);
      final question = language == 'ur'
          ? 'کیا فون کی ترتیبات الرٹس میں تاخیر کر سکتی ہیں؟'
          : 'Can phone settings delay alerts?';
      await tester.scrollUntilVisible(
        find.text(question),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await pumpBounded(tester);
      expect(find.text(question), findsOneWidget);
      await tester.tap(find.text(question));
      await pumpBounded(tester);
      expect(
        find.textContaining(
          language == 'ur'
              ? 'مینو کے نام ہر فون میں مختلف ہو سکتے ہیں۔'
              : 'Menu names vary by device.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('G-15 previews and persists language and theme selections', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/screen/G-15'));
    await pumpBounded(tester);

    expect(find.text('Demo preview · sample profile'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await pumpBounded(tester);
    await tester.tap(find.text('اردو'));
    await pumpBounded(tester);
    expect(find.text('زبان · تھیم'), findsOneWidget);
    final store = DemoStoreScope.of(tester.element(find.byType(GeneralScreen)));
    await store.flush();
    expect(store.stringValue('theme'), 'dark');
    expect(store.stringValue('language'), 'ur');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'G-13 edits and persists a local profile without changing blood group',
    (tester) async {
      disableMotionForTest();
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const LifeLinkApp(initialLocation: '/screen/G-13'),
      );
      await pumpBounded(tester);

      final nameField = find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == 'Full name',
      );
      await tester.enterText(nameField, 'Ayesha Malik');
      expect(find.text('Ayesha Malik'), findsOneWidget);
      for (
        var scroll = 0;
        scroll < 5 && find.text('Request change').evaluate().isEmpty;
        scroll++
      ) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -480));
        await pumpBounded(tester);
      }
      for (
        var scroll = 0;
        scroll < 5 && find.text('Request change').evaluate().isEmpty;
        scroll++
      ) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -480));
        await pumpBounded(tester);
      }
      await tester.ensureVisible(find.text('Request change'));
      await pumpBounded(tester);
      await tester.tap(find.text('Request change'));
      await pumpBounded(tester);
      expect(find.text('Request a blood-group change?'), findsOneWidget);
      await tester.tap(find.text('Save local request'));
      await pumpBounded(tester);

      await tester.tap(find.text('Save changes · this device only'));
      await pumpBounded(tester);
      final store = DemoStoreScope.of(
        tester.element(find.byType(GeneralScreen)),
      );
      await store.flush();
      final profile = store.mapValue('profile');
      expect(profile['name'], 'Ayesha Malik');
      expect(profile['bloodGroup'], 'A+');
      expect(store.boolValue('bloodGroupChangeRequestedDemo'), isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('G-13 requester view hides donor-only health fields', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const LifeLinkApp(initialLocation: '/screen/G-13?state=requester'),
    );
    await pumpBounded(tester);
    expect(
      find.text('Requester profile view. Donor-only details are hidden.'),
      findsOneWidget,
    );
    expect(find.text('Weight · kg'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'G-14 alert preferences persist locally and export stays Demo-only',
    (tester) async {
      disableMotionForTest();
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const LifeLinkApp(initialLocation: '/screen/G-14'),
      );
      await pumpBounded(tester);

      final urgentAlertsSwitch = find.byType(SwitchListTile).first;
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -420),
      );
      await pumpBounded(tester);
      await tester.ensureVisible(urgentAlertsSwitch);
      await tester.tap(urgentAlertsSwitch);
      await pumpBounded(tester);
      final store = DemoStoreScope.of(
        tester.element(find.byType(GeneralScreen)),
      );
      expect(store.boolValue('urgentAlertsEnabled', fallback: true), isFalse);

      for (
        var scroll = 0;
        scroll < 8 && find.text('Request a data export').evaluate().isEmpty;
        scroll++
      ) {
        await tester.drag(
          find.byType(CustomScrollView).first,
          const Offset(0, -420),
        );
        await pumpBounded(tester);
      }
      await tester.ensureVisible(find.text('Request a data export'));
      await pumpBounded(tester);
      await tester.tap(find.text('Request a data export'));
      await pumpBounded(tester);
      expect(store.boolValue('exportRequestedDemo'), isTrue);
      expect(
        find.textContaining('No export file or link was generated.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('G-13 and G-14 honor Urdu RTL, dark mode and 200% text', (
    tester,
  ) async {
    disableMotionForTest();
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({'language': 'ur', 'theme': 'dark'}),
    });
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final screenId in ['G-13', 'G-14', 'G-15', 'G-16', 'G-17']) {
      await tester.pumpWidget(
        LifeLinkApp(initialLocation: '/screen/$screenId'),
      );
      await pumpBounded(tester);
      expect(
        Directionality.of(tester.element(find.byType(GeneralScreen))),
        TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
    }
  });

  for (final topic in ['don', 'elig', 'disc', 'terms', 'privacy']) {
    testWidgets('G-18 renders the $topic guide from local content', (
      tester,
    ) async {
      disableMotionForTest();
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        LifeLinkApp(initialLocation: '/screen/G-18?topic=$topic'),
      );
      await pumpBounded(tester);
      expect(find.byType(GeneralScreen), findsOneWidget);
      expect(find.byType(Text), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  for (final state in [
    'conflict',
    'bloodGroupPending',
    'phonePending',
    'requester',
  ]) {
    testWidgets('G-13 renders $state variant', (tester) async {
      disableMotionForTest();
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        LifeLinkApp(initialLocation: '/screen/G-13?state=$state'),
      );
      await pumpBounded(tester);
      expect(find.byType(GeneralScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final state in [
    'permissionDenied',
    'availabilityOff',
    'exportPending',
    'deletionPending',
  ]) {
    testWidgets('G-14 renders $state variant', (tester) async {
      disableMotionForTest();
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        LifeLinkApp(initialLocation: '/screen/G-14?state=$state'),
      );
      await pumpBounded(tester);
      expect(find.byType(GeneralScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final screenId in ['G-13', 'G-14', 'G-15', 'G-16', 'G-17']) {
    for (final state in ['loading', 'empty', 'error', 'offline', 'success']) {
      testWidgets('$screenId renders $state state', (tester) async {
        disableMotionForTest();
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          LifeLinkApp(initialLocation: '/screen/$screenId?state=$state'),
        );
        await pumpBounded(tester);
        expect(find.byType(GeneralScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
