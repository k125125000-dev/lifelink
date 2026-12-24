/// FR-GEN-001 (Urdu right-to-left support).
///
/// Wraps a blood group, code, phone number or other Latin/digit value in a
/// left-to-right isolate (U+2066 … U+2069). Without it, right-to-left text
/// moves trailing or leading symbols, so "A+" is shown as "+A".
///
/// Values that are empty or contain Arabic-script letters (for example the
/// Urdu "not set" fallback) are returned unchanged.
String ltrIsolate(String value) {
  if (value.isEmpty || _arabicScript.hasMatch(value)) return value;
  return '\u2066$value\u2069';
}

final RegExp _arabicScript = RegExp('[\u0600-\u06FF\u0750-\u077F]');
