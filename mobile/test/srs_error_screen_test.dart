import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/general/general_screen.dart';
import 'package:lifelink_mobile/features/general/srs_error_screen.dart';
import 'package:lifelink_mobile/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  const errors = {
    'UNITS_EXCEEDED': 'srsErrorUnitsExceeded',
    'AUTH_LOCKED': 'srsErrorAuthLocked',
    'QR_INVALID': 'srsErrorQrInvalid',
    'QR_EXPIRED': 'srsErrorQrExpired',
    'RATE_LIMITED': 'srsErrorRateLimited',
    'INVALID_STATE_TRANSITION': 'srsErrorInvalidTransition',
  };

  for (final language in ['en', 'ur']) {
    for (final entry in errors.entries) {
      testWidgets('${entry.key} error guidance in $language at 200%', (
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
          LifeLinkApp(initialLocation: '/error/${entry.key}'),
        );
        await pumpBounded(tester);

        expect(find.byType(SrsErrorScreen), findsOneWidget);
        expect(find.text(entry.key), findsOneWidget);
        final l10n = AppLocalizations.of(
          tester.element(find.byType(SrsErrorScreen)),
        );
        expect(find.text(l10n.text('srsErrorTitle')), findsOneWidget);
        expect(find.text(l10n.text(entry.value)), findsOneWidget);
        final helpAction = find.text(l10n.text('srsErrorHelp'));
        await tester.scrollUntilVisible(
          helpAction,
          220,
          scrollable: find.byType(Scrollable).first,
        );
        await pumpBounded(tester);
        await tester.tap(helpAction);
        await pumpBounded(tester);
        expect(find.byType(GeneralScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('unsupported error identifiers are not echoed to users', (
    tester,
  ) async {
    disableMotionForTest();
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const LifeLinkApp(initialLocation: '/error/untrusted-detail'),
    );
    await pumpBounded(tester);

    expect(find.text('UNKNOWN'), findsOneWidget);
    expect(find.text('untrusted-detail'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
