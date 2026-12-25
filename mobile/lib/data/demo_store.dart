import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local-only persistence for sample journeys and Demo preferences.
class DemoStore extends ChangeNotifier {
  DemoStore({SharedPreferences? preferences}) : _preferences = preferences;

  static Future<bool> Function() connectivityProbe = _probeConnectivity;

  static Future<bool> _probeConnectivity() async {
    try {
      final addresses = await InternetAddress.lookup(
        'example.com',
      ).timeout(const Duration(seconds: 3));
      return addresses.isNotEmpty && addresses.first.rawAddress.isNotEmpty;
    } on Object {
      return false;
    }
  }

  static const storageKey = 'lifelink.demo.v1';

  static final Map<String, Object?> _defaults = {
    'language': 'en',
    'theme': 'system',
    'largeText': false,
    'role': '',
    'termsAccepted': false,
    'approximateLocation': false,
    'liveLocationConsent': false,
    'profile': {
      'name': 'Sample donor',
      'birthYear': '1990',
      'birthMonth': '06',
      'gender': 'Not set',
      'bloodGroup': 'A+',
      'weightKg': '60',
      'cityArea': 'Sample City',
      'donorRole': true,
    },
    'availability': false,
    'availabilityUntil': '',
    'quietHours': true,
    'quietStartMinutes': 1380,
    'quietEndMinutes': 360,
    'emergencyOverride': false,
    'dailyAlertCap': 3,
    'doNotContact': false,
    'urgentAlertsEnabled': true,
    'remindersEnabled': true,
    'systemMessagesEnabled': true,
    'exportRequestedDemo': false,
    'deletionRequestedDemo': false,
    'smsConsent': false,
    'analyticsConsent': false,
    'bloodGroupChangeRequestedDemo': false,
    'phoneChangeRequestedDemo': false,
    'notificationsEnabled': false,
    'networkOnline': null,
    'inbox': [
      {
        'id': 'sample-alert-01',
        'icon': 'drop',
        'type': 'urgent',
        'title': 'Sample donor alert',
        'message': 'Sample request · A+ · 2 units · Sample Hospital 1',
        'read': false,
        'time': 'Now',
      },
      {
        'id': 'sample-update-01',
        'icon': 'shd',
        'type': 'updates',
        'title': 'Sample request update',
        'message': 'Sample status · verified by sample staff',
        'read': false,
        'time': '9:00 AM',
      },
      {
        'id': 'sample-urgent-02',
        'icon': 'cal',
        'type': 'urgent',
        'title': 'Sample cooldown reminder',
        'message': 'Sample eligibility returns in 12 days · sample data',
        'read': true,
        'time': '8:15 AM',
      },
      {
        'id': 'sample-update-02',
        'icon': 'route',
        'type': 'updates',
        'title': 'Sample centre update',
        'message': 'Sample blood bank updated its opening hours',
        'read': true,
        'time': '4 Dec',
      },
    ],
    'requestDraft': <String, Object?>{},
    'reports': <Object?>[],
    'reportDraft': <String, Object?>{},
    'requests': <Object?>[],
    'donorStage': 'alerted',
    'donorEtaStartedAt': 0,
    'donorQrIssuedAt': 0,
    'donorQrUsed': false,
    'donorHistory': <Object?>[],
    'cooldownUntil': 0,
    'eligibilityConfig': {
      'maleIntervalDays': 84,
      'femaleIntervalDays': 112,
      'reviewLabel': 'Sample configuration · medical review pending',
    },
    'campaignBookings': <Object?>[],
    'outbox': <Object?>[],
  };

  SharedPreferences? _preferences;
  final Map<String, Object?> _values = _clone(_defaults);
  Future<void> _writeQueue = Future<void>.value();
  bool _loaded = false;

  bool get isLoaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;
    try {
      _preferences ??= await SharedPreferences.getInstance();
      final encoded = _preferences!.getString(storageKey);
      if (encoded != null) {
        final decoded = jsonDecode(encoded);
        if (decoded is Map) {
          _values
            ..clear()
            ..addAll(_clone(_defaults))
            ..addAll(Map<String, Object?>.from(decoded));
        }
      }
    } on Object {
      // Keep Demo flows usable in unsupported shells and widget tests.
    }
    _loaded = true;
    notifyListeners();
  }

  Object? value(String key) => _values[key];

  String stringValue(String key, {String fallback = ''}) =>
      _values[key] is String ? _values[key]! as String : fallback;

  bool boolValue(String key, {bool fallback = false}) =>
      _values[key] is bool ? _values[key]! as bool : fallback;

  int intValue(String key, {int fallback = 0}) =>
      _values[key] is int ? _values[key]! as int : fallback;

  Map<String, Object?> mapValue(String key) {
    final entry = _values[key];
    return entry is Map
        ? Map<String, Object?>.from(entry)
        : <String, Object?>{};
  }

  List<Map<String, Object?>> listValue(String key) {
    final entry = _values[key];
    if (entry is! List) return const [];
    return [
      for (final item in entry)
        if (item is Map) Map<String, Object?>.from(item),
    ];
  }

  void setValue(String key, Object? value) {
    _values[key] = value;
    notifyListeners();
    unawaited(_persist());
  }

  void setMapValue(String key, Map<String, Object?> value) =>
      setValue(key, Map<String, Object?>.from(value));

  void appendMap(String key, Map<String, Object?> value) {
    final entries = listValue(key).toList()
      ..add(Map<String, Object?>.from(value));
    setValue(key, entries);
  }

  void enqueue(String action, {Map<String, Object?> payload = const {}}) {
    appendMap('outbox', {
      'id': 'demo-${DateTime.now().microsecondsSinceEpoch}',
      'action': action,
      'payload': payload,
      'state': 'queued',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
  }

  void syncOutbox() {
    setValue(
      'outbox',
      listValue(
        'outbox',
      ).map((entry) => {...entry, 'state': 'synced-demo'}).toList(),
    );
  }

  Future<bool> refreshConnectivity() async {
    final online = await connectivityProbe();
    _values['networkOnline'] = online;
    notifyListeners();
    return online;
  }

  Future<void> flush() => _writeQueue;

  void reset() {
    _values
      ..clear()
      ..addAll(_clone(_defaults));
    notifyListeners();
    unawaited(_persist());
  }

  Future<void> _persist() async {
    final snapshot = jsonEncode(_values);
    _writeQueue = _writeQueue.then((_) async {
      try {
        _preferences ??= await SharedPreferences.getInstance();
        await _preferences!.setString(storageKey, snapshot);
      } on Object {
        // Persistence failures must not block a local sample interaction.
      }
    });
    await _writeQueue;
  }

  static Map<String, Object?> _clone(Map<String, Object?> values) =>
      Map<String, Object?>.from(jsonDecode(jsonEncode(values)) as Map);
}

class DemoStoreScope extends InheritedNotifier<DemoStore> {
  const DemoStoreScope({
    required DemoStore notifier,
    required super.child,
    super.key,
  }) : super(notifier: notifier);

  static DemoStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DemoStoreScope>()!.notifier!;
}
