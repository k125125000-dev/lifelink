import 'package:flutter_test/flutter_test.dart';

/// Advances finite route and entrance transitions without waiting on tickers
/// that may be intentionally perpetual in production widgets.
Future<void> pumpBounded(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
}
