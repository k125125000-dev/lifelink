import 'bidi.dart';

/// FR-GEN-001: Demo records are stored in English. This gives the Urdu layout
/// Urdu text for the known sample values only; anything a person typed is
/// returned unchanged. No medical wording is added here.
String localizedSample(String value, {required bool urdu}) {
  if (!urdu) return value;
  return value.split(' · ').map(_part).join(' · ');
}

final RegExp _units = RegExp(r'^(\d+) units?$');
final RegExp _hospital = RegExp(r'^Sample Hospital(?: (\d+))?$');
final RegExp _group = RegExp(r'^(AB|A|B|O)[+−-]$');

const Map<String, String> _urdu = {
  'Sample donor': 'نمونہ عطیہ دہندہ',
  'Sample donor alert': 'نمونہ عطیہ دہندہ الرٹ',
  'Sample request': 'نمونہ درخواست',
  'Sample request update': 'نمونہ درخواست اپ ڈیٹ',
  'Sample status': 'نمونہ حیثیت',
  'verified by sample staff': 'نمونہ عملے سے تصدیق شدہ',
  'Whole blood': 'مکمل خون',
  'Sample component': 'نمونہ جزو',
  'Sample units': 'نمونہ یونٹ',
  'urgent': 'فوری',
  'emergency': 'ہنگامی',
  'scheduled': 'طے شدہ',
};

String _part(String part) {
  final known = _urdu[part];
  if (known != null) return known;
  final units = _units.firstMatch(part);
  if (units != null) return '${units[1]} یونٹ';
  final hospital = _hospital.firstMatch(part);
  if (hospital != null) {
    return ['نمونہ ہسپتال', if (hospital[1] != null) hospital[1]!].join(' ');
  }
  return _group.hasMatch(part) ? ltrIsolate(part) : part;
}
