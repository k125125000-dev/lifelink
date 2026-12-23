import 'dart:async';

import 'package:flutter/widgets.dart';

/// Coordinates delivered only while an explicitly consented foreground
/// navigation session is active. Callers must not persist fixes in Demo mode.
class LocationFix {
  const LocationFix({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

/// Boundary for a native foreground-service location implementation.
/// Background tracking is intentionally not part of this interface.
abstract interface class LocationService {
  Future<bool> startForegroundTracking();
  Future<void> stopForegroundTracking();
  Stream<LocationFix> get fixes;
}

/// Safe default until a platform foreground-service adapter is configured.
class NoopLocationService implements LocationService {
  const NoopLocationService();

  @override
  Stream<LocationFix> get fixes => const Stream<LocationFix>.empty();

  @override
  Future<bool> startForegroundTracking() async => false;

  @override
  Future<void> stopForegroundTracking() async {}
}

/// Deterministic location service for widget tests.
class FakeLocationService implements LocationService {
  final StreamController<LocationFix> _controller =
      StreamController<LocationFix>.broadcast();
  bool allowStart = true;
  bool isTracking = false;
  int startCount = 0;
  int stopCount = 0;

  @override
  Stream<LocationFix> get fixes => _controller.stream;

  @override
  Future<bool> startForegroundTracking() async {
    startCount++;
    isTracking = allowStart;
    return allowStart;
  }

  @override
  Future<void> stopForegroundTracking() async {
    stopCount++;
    isTracking = false;
  }

  void emit(LocationFix fix) => _controller.add(fix);

  Future<void> dispose() => _controller.close();
}

class LocationServiceScope extends InheritedWidget {
  const LocationServiceScope({
    super.key,
    required this.service,
    required super.child,
  });

  final LocationService service;

  static LocationService of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<LocationServiceScope>()
          ?.service ??
      const NoopLocationService();

  @override
  bool updateShouldNotify(LocationServiceScope oldWidget) =>
      !identical(service, oldWidget.service);
}
