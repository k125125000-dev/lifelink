import 'package:material_ui/material_ui.dart';

import '../../design_system/widgets/foundation_widgets.dart';
import 'async_state.dart';

class LLAsyncView<T> extends StatelessWidget {
  const LLAsyncView({
    super.key,
    required this.state,
    required this.dataBuilder,
  });
  final LLAsyncState<T> state;
  final Widget Function(BuildContext context, T data) dataBuilder;

  @override
  Widget build(BuildContext context) {
    if (state is LLLoading<T>) return const LLSkeleton(height: 72);
    if (state is LLData<T>) {
      return dataBuilder(context, (state as LLData<T>).value);
    }
    if (state is LLSuccess<T>) {
      return dataBuilder(context, (state as LLSuccess<T>).value);
    }
    if (state is LLEmpty<T>) {
      return const LLEmptyState(
        title: 'Nothing here yet',
        message: 'There is no content to show right now.',
      );
    }
    if (state is LLError<T>) {
      final error = state as LLError<T>;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LLBanner(message: error.message, kind: LLBannerKind.error),
          if (error.retry != null)
            TextButton.icon(
              onPressed: error.retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
        ],
      );
    }
    if (state is LLOffline<T>) {
      final offline = state as LLOffline<T>;
      if (offline.cachedValue != null) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LLBanner(
              message: 'Offline · showing saved information',
              kind: LLBannerKind.offline,
            ),
            dataBuilder(context, offline.cachedValue as T),
          ],
        );
      }
      return const LLEmptyState(
        title: 'You are offline',
        message: 'Reconnect to load this information.',
        icon: Icons.wifi_off,
      );
    }
    return const SizedBox.shrink();
  }
}
