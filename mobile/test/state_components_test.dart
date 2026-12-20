import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/core/state/async_state.dart';
import 'package:lifelink_mobile/core/state/async_view.dart';
import 'package:lifelink_mobile/design_system/app_theme.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:material_ui/material_ui.dart';

Widget harness<T>(LLAsyncState<T> state) => MaterialApp(
  theme: LifeLinkTheme.light(),
  home: Scaffold(
    body: LLAsyncView<T>(
      state: state,
      dataBuilder: (_, value) => Text('value:$value'),
    ),
  ),
);

void main() {
  testWidgets(
    'loading, data, empty, error and offline-cached states are distinct',
    (tester) async {
      await tester.pumpWidget(harness(const LLLoading<String>()));
      expect(find.byType(LLSkeleton), findsOneWidget);

      await tester.pumpWidget(harness(const LLData<String>('live')));
      expect(find.text('value:live'), findsOneWidget);

      await tester.pumpWidget(harness(const LLEmpty<String>()));
      expect(find.text('Nothing here yet'), findsOneWidget);

      await tester.pumpWidget(harness(const LLError<String>('Retry required')));
      expect(find.text('Retry required'), findsOneWidget);

      await tester.pumpWidget(
        harness(const LLOffline<String>(cachedValue: 'cached')),
      );
      expect(find.textContaining('Offline'), findsOneWidget);
      expect(find.text('value:cached'), findsOneWidget);
    },
  );
}
