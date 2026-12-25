import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/core/text/sample_copy.dart';

/// FR-GEN-001: Urdu copy must not silently fall back to English.
void main() {
  // Latin text that stays Latin in Urdu, each with its reason.
  const allowedLatin = <String, String>{
    'LifeLink': 'brand name',
    'GPS': 'technical acronym in common Urdu use',
    'SMS': 'technical acronym in common Urdu use',
    'OTP': 'technical acronym in common Urdu use',
    'PDF': 'file format name',
    'MB': 'unit symbol',
    'ETA': 'acronym used by the design',
    'YYYY': 'date input format',
    'MM': 'date input format',
    'DD': 'date input format',
    'OQ': 'open question reference shown on unreviewed sample content',
    'UNITS_EXCEEDED': 'SRS error code',
  };
  final latinWord = RegExp('[A-Za-z][A-Za-z_]+');
  final urduScript = RegExp('[\u0600-\u06FF]');

  Iterable<String> unexplained(String value) => latinWord
      .allMatches(
        value
            .replaceAll(RegExp(r'\$\{[^}]*\}?|\$\w+|\{\w+\}'), '')
            .replaceAll(RegExp(r'\\u[0-9a-fA-F]{4}'), ''),
      )
      .map((match) => match[0]!)
      .where((word) => !allowedLatin.containsKey(word));

  Map<String, dynamic> arb(String name) =>
      jsonDecode(File('lib/l10n/arb/$name').readAsStringSync())
          as Map<String, dynamic>;

  test('FR-GEN-001 Urdu ARB has no unexplained English', () {
    final english = arb('app_en.arb');
    final urdu = arb('app_ur.arb');
    final problems = <String>[];
    for (final entry in english.entries) {
      if (entry.key.startsWith('@')) continue;
      final value = urdu[entry.key] as String?;
      if (value == null) {
        problems.add('${entry.key}: missing');
      } else if (unexplained(value).isNotEmpty) {
        problems.add('${entry.key}: $value');
      }
    }
    expect(problems, isEmpty);
  });

  test('FR-GEN-001 inline en/ur pairs carry real Urdu', () {
    final pair = RegExp(
      r"(?:_c|_copy)\(\s*'((?:[^'\\\n]|\\.)*)',\s*'((?:[^'\\\n]|\\.)*)',?\s*\)",
    );
    final problems = <String>[];
    for (final file in Directory('lib/features').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      for (final match in pair.allMatches(file.readAsStringSync())) {
        final english = match[1]!;
        final urdu = match[2]!;
        if (english == 'LifeLink') continue;
        if (!urduScript.hasMatch(urdu) && latinWord.hasMatch(urdu)) {
          problems.add('${file.path}: $english');
        }
      }
    }
    expect(problems, isEmpty);
  });

  test(
    'FR-GEN-001 sample values are shown in Urdu, typed values untouched',
    () {
      expect(localizedSample('Whole blood', urdu: true), 'مکمل خون');
      expect(localizedSample('2 units', urdu: true), '2 یونٹ');
      expect(
        localizedSample('Sample Hospital 1', urdu: true),
        'نمونہ ہسپتال 1',
      );
      expect(localizedSample('Ayesha Khan', urdu: true), 'Ayesha Khan');
      expect(localizedSample('Whole blood', urdu: false), 'Whole blood');
    },
  );
}
