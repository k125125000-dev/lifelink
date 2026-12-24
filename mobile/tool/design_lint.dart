import 'dart:io';

final _rawColor = RegExp(
  r'\b(?:Color\s*\(\s*0x[0-9a-fA-F]+|'
  r'Color\.from(?:ARGB|RGBO)\s*\(|Colors\.(?!transparent\b))',
);
final _rawDuration = RegExp(
  r'\bDuration\s*\(\s*'
  r'(?:days|hours|minutes|seconds|milliseconds|microseconds)\s*:|'
  r'\bDuration\.(?:microseconds|milliseconds|seconds|minutes|hours|days)\s*\(',
);
final _rawRadius = RegExp(r'\bBorderRadius\.(?:circular|all)\s*\(\s*\d');

Future<void> main() async {
  final violations = <String>[];
  final lib = Directory('lib');
  await for (final entity in lib.list(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    if (entity.path.contains('/generated/')) continue;
    if (entity.path.endsWith('/design_tokens.dart') ||
        entity.path.endsWith('/motion_tokens.dart')) {
      continue;
    }
    final lines = await entity.readAsLines();
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (_rawColor.hasMatch(line)) {
        violations.add('${entity.path}:${i + 1}: raw color; use design tokens');
      }
      if (_rawDuration.hasMatch(line)) {
        violations.add(
          '${entity.path}:${i + 1}: raw duration; use motion tokens',
        );
      }
      if (_rawRadius.hasMatch(line)) {
        violations.add(
          '${entity.path}:${i + 1}: raw radius; use design tokens',
        );
      }
    }
  }
  if (violations.isNotEmpty) {
    stderr.writeln(violations.join('\n'));
    exitCode = 1;
    return;
  }
  stdout.writeln('Design token lint passed.');
}
