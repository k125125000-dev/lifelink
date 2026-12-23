import 'package:flutter/foundation.dart';

/// Explicit presentation states shared by features. `offline` may carry cached
/// data; UI must label it as cached rather than implying freshness.
sealed class LLAsyncState<T> {
  const LLAsyncState();
}

@immutable
final class LLIdle<T> extends LLAsyncState<T> {
  const LLIdle();
}

@immutable
final class LLLoading<T> extends LLAsyncState<T> {
  const LLLoading();
}

@immutable
final class LLData<T> extends LLAsyncState<T> {
  const LLData(this.value);
  final T value;
}

@immutable
final class LLEmpty<T> extends LLAsyncState<T> {
  const LLEmpty();
}

@immutable
final class LLError<T> extends LLAsyncState<T> {
  const LLError(this.message, {this.retry});
  final String message;
  final VoidCallback? retry;
}

@immutable
final class LLOffline<T> extends LLAsyncState<T> {
  const LLOffline({this.cachedValue, this.lastUpdated});
  final T? cachedValue;
  final DateTime? lastUpdated;
}

@immutable
final class LLSuccess<T> extends LLAsyncState<T> {
  const LLSuccess(this.value);
  final T value;
}
