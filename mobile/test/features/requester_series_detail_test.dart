import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:lifelink_mobile/features/requester/request_series_detail_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_pump.dart';

void main() {
  Map<String, Object?> sampleSeries() {
    final start = DateTime.now().add(const Duration(days: 30));
    return {
      'id': 'demo-series-test',
      'bloodGroup': 'A+',
      'component': 'red_cells',
      'units': 2,
      'intervalDays': 21,
      'occurrenceCount': 3,
      'firstOccurrenceMillis': start.millisecondsSinceEpoch,
      'approvalStatus': 'pending',
      'occurrences': [
        for (var index = 0; index < 3; index++)
          {
            'index': index + 1,
            'dateMillis': start
                .add(Duration(days: 21 * index))
                .millisecondsSinceEpoch,
            'state': 'scheduled',
            'donorCommitments': 0,
            'sample': true,
          },
      ],
      'sample': true,
    };
  }

  Future<DemoStore> launch(
    WidgetTester tester, {
    String state = 'success',
    Map<String, Object?>? series,
  }) async {
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'activeSeries': series ?? <String, Object?>{},
        'series': series == null ? <Object?>[] : [series],
      }),
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      LifeLinkApp(
        key: ValueKey(state),
        initialLocation: '/screen/R-13?state=$state&id=demo-series-test',
      ),
    );
    await pumpBounded(tester);
    return DemoStoreScope.of(
      tester.element(find.byType(RequestSeriesDetailScreen)),
    );
  }

  testWidgets('R-13 cancels one occurrence without ending its series', (
    tester,
  ) async {
    final sample = sampleSeries();
    final store = await launch(tester, state: 'offline', series: sample);

    expect(find.byType(RequestSeriesDetailScreen), findsOneWidget);
    expect(find.text('Pending sample staff approval'), findsOneWidget);
    expect(
      find.textContaining('Live search is scheduled to start seven days'),
      findsOneWidget,
    );
    expect(find.text('Occurrence 1'), findsOneWidget);

    await tester.tap(find.text('Occurrence 1'));
    await pumpBounded(tester);
    await tester.tap(find.text('Cancel only this occurrence'));
    await pumpBounded(tester);
    expect(
      find.textContaining('Only this date will be cancelled'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel occurrence'));
    await pumpBounded(tester);

    final updated = store.mapValue('activeSeries');
    final occurrences = (updated['occurrences'] as List? ?? const [])
        .whereType<Map<Object?, Object?>>()
        .map(Map<String, Object?>.from)
        .toList();
    expect(occurrences.first['state'], 'cancelled');
    expect(occurrences[1]['state'], 'scheduled');
    expect(updated['occurrenceCount'], 3);
  });

  testWidgets('R-13 provides loading, empty and recoverable error states', (
    tester,
  ) async {
    await launch(tester, state: 'loading');
    expect(find.byType(LLSkeleton), findsOneWidget);

    await launch(tester, state: 'empty');
    expect(find.text('No series selected'), findsOneWidget);

    await launch(tester, state: 'error');
    expect(
      find.text('Sample series details could not be loaded.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    await pumpBounded(tester);
    expect(find.text('No series selected'), findsOneWidget);
  });
}
