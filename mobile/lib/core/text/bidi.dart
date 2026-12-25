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

/// Isolates every left-to-right value inside a mixed string.
///
/// A time such as `9:00 AM`, a date such as `4 Dec` or a count such as
/// `2 units` is a single visual unit. In a right-to-left paragraph the bidi
/// algorithm is allowed to move its words around, which is why `9:00 AM` can
/// come out as `AM 9:00`. Wrapping the run in U+2066 … U+2069 pins it.
///
/// Strings with no Arabic-script letters are returned unchanged (the paragraph
/// direction already keeps them intact), so English copy and its tests are
/// untouched.
String isolateValueRuns(String value) {
  if (value.isEmpty || !_arabicScript.hasMatch(value)) return value;
  return value.replaceAllMapped(_ltrRun, (match) {
    final run = match.group(0)!;
    return run.trim().isEmpty ? run : '\u2066$run\u2069';
  });
}

/// A run of printable ASCII, plus any single spaces that join two such runs,
/// so `9:00 AM` and `A+ · 2 units` stay one isolate each.
final RegExp _ltrRun = RegExp(r'[!-~]+(?: [!-~]+)*');
