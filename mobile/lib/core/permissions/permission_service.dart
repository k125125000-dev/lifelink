import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

/// Permission outcome obtained from the operating system, not a saved
/// preference.
enum PermissionOutcome {
  granted,
  provisional,
  denied,
  permanentlyDenied,
  restricted,
}

/// Foreground location access; [approximate] is enough for area matching only.
enum LocationOutcome {
  approximate,
  precise,
  denied,
  permanentlyDenied,
  restricted,
}

abstract interface class PermissionService {
  Future<PermissionOutcome> checkNotifications();
  Future<PermissionOutcome> requestNotifications();
  Future<LocationOutcome> checkForegroundLocation();
  Future<LocationOutcome> requestAreaLocation();
  Future<LocationOutcome> requestPreciseLocation();
  Future<bool> openSettings();
}

/// Platform implementation. Android location requests use the location group,
/// which requests coarse and fine together so Android 12+ can offer
/// Approximate.
/// No background permission is ever requested.
class PlatformPermissionService implements PermissionService {
  const PlatformPermissionService();

  @override
  Future<PermissionOutcome> checkNotifications() async =>
      _mapNotification(await ph.Permission.notification.status);

  @override
  Future<PermissionOutcome> requestNotifications() async =>
      _mapNotification(await ph.Permission.notification.request());

  @override
  Future<LocationOutcome> checkForegroundLocation() async {
    final status = await ph.Permission.locationWhenInUse.status;
    return await _locationOutcome(status, fromRequest: false);
  }

  @override
  Future<LocationOutcome> requestAreaLocation() async {
    final status = await ph.Permission.location.request();
    return await _locationOutcome(status, fromRequest: true);
  }

  @override
  Future<LocationOutcome> requestPreciseLocation() async {
    // The same foreground permission group requests coarse + fine together.
    // A coarse-only grant is not accepted as precise live-location consent.
    final status = await ph.Permission.locationWhenInUse.request();
    return await _locationOutcome(status, fromRequest: true);
  }

  @override
  Future<bool> openSettings() => ph.openAppSettings();

  PermissionOutcome _mapNotification(ph.PermissionStatus status) {
    if (status.isGranted) return PermissionOutcome.granted;
    if (status.isProvisional) return PermissionOutcome.provisional;
    if (status.isRestricted) return PermissionOutcome.restricted;
    if (status.isPermanentlyDenied) {
      return PermissionOutcome.permanentlyDenied;
    }
    return PermissionOutcome.denied;
  }

  Future<LocationOutcome> _locationOutcome(
    ph.PermissionStatus status, {
    required bool fromRequest,
  }) async {
    if (status.isGranted) {
      final accuracy = await Geolocator.getLocationAccuracy();
      return accuracy == LocationAccuracyStatus.precise
          ? LocationOutcome.precise
          : LocationOutcome.approximate;
    }
    if (status.isRestricted) return LocationOutcome.restricted;
    // On Android, a pre-request status cannot identify permanent denial.
    // Only request() may report permanentlyDenied; never infer it from status.
    if (fromRequest && status.isPermanentlyDenied) {
      return LocationOutcome.permanentlyDenied;
    }
    return LocationOutcome.denied;
  }
}

/// Deterministic permission service for widget tests and Demo test journeys.
/// The app still labels Demo content; no OS grant is inferred by this fake.
class FakePermissionService implements PermissionService {
  PermissionOutcome notificationState = PermissionOutcome.denied;
  PermissionOutcome notificationRequestResult = PermissionOutcome.granted;
  LocationOutcome locationState = LocationOutcome.denied;
  LocationOutcome areaRequestResult = LocationOutcome.approximate;
  LocationOutcome preciseRequestResult = LocationOutcome.precise;
  int notificationRequestCount = 0;
  int areaRequestCount = 0;
  int preciseRequestCount = 0;
  bool settingsOpened = false;

  @override
  Future<PermissionOutcome> checkNotifications() async => notificationState;

  @override
  Future<PermissionOutcome> requestNotifications() async {
    notificationRequestCount++;
    return notificationState = notificationRequestResult;
  }

  @override
  Future<LocationOutcome> checkForegroundLocation() async => locationState;

  @override
  Future<LocationOutcome> requestAreaLocation() async {
    areaRequestCount++;
    return locationState = areaRequestResult;
  }

  @override
  Future<LocationOutcome> requestPreciseLocation() async {
    preciseRequestCount++;
    return locationState = preciseRequestResult;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened = true;
    return true;
  }
}

class PermissionServiceScope extends InheritedWidget {
  const PermissionServiceScope({
    super.key,
    required this.service,
    required super.child,
  });

  final PermissionService service;

  static PermissionService of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<PermissionServiceScope>();
    assert(
      scope != null,
      'PermissionServiceScope is missing above this context.',
    );
    return scope!.service;
  }

  @override
  bool updateShouldNotify(PermissionServiceScope oldWidget) =>
      !identical(service, oldWidget.service);
}
