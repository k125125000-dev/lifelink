import 'package:material_ui/material_ui.dart';

import '../design_tokens.dart';

/// Line icons copied verbatim from the primary design source
/// (`LifeLink_Master_Prototype.html`, its `IC` map, viewBox `0 0 24 24`).
///
/// These are the prototype's own 24×24 path strings, so stroke weight, joins
/// and proportions match the design instead of a Material glyph. Colour is
/// always passed from design tokens at the call site.
const Map<String, String> llIconPaths = {
  'drop': 'M12 3C12 3 6 10 6 14a6 6 0 0012 0c0-4-6-11-6-11z',
  'shd': 'M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6zM9 12l2 2 4-4',
  'route': 'M6 19a2 2 0 100-4 2 2 0 000 4zM18 9a2 2 0 100-4 2 2 0 000 4z'
      'M8 17h6a3 3 0 000-6h-4a3 3 0 010-6h6',
  'heart': 'M12 20S4 14 4 9a4.5 4.5 0 018-2 4.5 4.5 0 018 2c0 5-8 11-8 11z',
  'cal': 'M5 5h14v15H5zM5 10h14M9 3v4M15 3v4',
  'clock': 'M12 7v5l3 2M12 21a9 9 0 100-18 9 9 0 000 18z',
  'pin': 'M12 21s-7-6-7-11a7 7 0 1014 0c0 5-7 11-7 11z'
      'M12 12a2 2 0 100-4 2 2 0 000 4z',
  'chk': 'M5 12.5l4.5 4.5L19 7.5',
  'bell': 'M6 16V11a6 6 0 0112 0v5l2 2H4zM10 20a2 2 0 004 0',
  'user': 'M12 12a4 4 0 100-8 4 4 0 000 8zM4 21c0-4 4-6 8-6s8 2 8 6',
  'chev': 'M9 6l6 6-6 6',
};

/// Draws one of [llIconPaths] as a stroked vector at the requested size.
///
/// Accepts a key of [llIconPaths] (`'drop'`) or raw path data. The prototype
/// renders every `.ic` as a stroked 24×24 path with round caps and joins, so
/// only the colour token differs here.
class LLVectorIcon extends StatelessWidget {
  const LLVectorIcon(
    this.icon, {
    super.key,
    this.size = 24,
    required this.color,
    this.strokeWidth = 2,
    this.semanticLabel,
  });

  final String icon;
  final double size;
  final Color color;
  final double strokeWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final data = llIconPaths[icon] ?? icon;
    final painted = SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _VectorPainter(data, color, strokeWidth)),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: painted);
    return Semantics(label: semanticLabel, child: painted);
  }
}

class _VectorPainter extends CustomPainter {
  const _VectorPainter(this.data, this.color, this.strokeWidth);

  final String data;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 24;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color
      ..strokeWidth = strokeWidth * scale;
    canvas
      ..save()
      ..scale(scale)
      ..drawPath(parseSvgPath(data), paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_VectorPainter old) =>
      old.data != data ||
      old.color != color ||
      old.strokeWidth != strokeWidth;
}

/// 40 px circle used by the inbox rows: the crimson token for urgent items,
/// the deep ink token otherwise, with the design's own glyph in pure white.
class LLIconMedallion extends StatelessWidget {
  const LLIconMedallion({
    required this.icon,
    required this.urgent,
    this.size = 40,
    this.semanticLabel,
    super.key,
  });

  final String icon;
  final bool urgent;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? LLColors.deepCrimson : LLColors.deepShadow;
    final shadow = urgent ? LLColors.lifeRed : ink;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: urgent
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [LLColors.redTint50, LLColors.lifeRed],
              )
            : null,
        color: urgent ? null : ink,
        boxShadow: [
          BoxShadow(
            color: shadow.withValues(alpha: .28),
            blurRadius: size * .35,
            offset: Offset(0, size * .1),
          ),
        ],
      ),
      child: Center(
        child: LLVectorIcon(
          icon,
          size: size * .5,
          color: LLColors.pureWhite,
          semanticLabel: semanticLabel,
        ),
      ),
    );
  }
}

/// Minimal SVG path parser for the command set the primary source uses:
/// `M m L l H h V v C c S s Q q T t A a Z z`, absolute and relative.
Path parseSvgPath(String data) {
  final path = Path();
  final tokens = _tokenize(data);
  var i = 0;
  var command = '';
  var lastCommand = '';
  var current = Offset.zero;
  var start = Offset.zero;
  var lastControl = Offset.zero;

  Offset absolute(double x, double y) =>
      command == command.toLowerCase() ? current + Offset(x, y) : Offset(x, y);

  while (i < tokens.length) {
    if (tokens[i] is String) {
      command = tokens[i] as String;
      i++;
    }
    if (command == 'z' || command == 'Z') {
      path.close();
      current = start;
      lastCommand = command;
      continue;
    }
    switch (command.toUpperCase()) {
      case 'M':
        current = absolute(_number(tokens, i), _number(tokens, i + 1));
        i += 2;
        start = current;
        path.moveTo(current.dx, current.dy);
      case 'L':
        current = absolute(_number(tokens, i), _number(tokens, i + 1));
        i += 2;
        path.lineTo(current.dx, current.dy);
      case 'H':
        final x = _number(tokens, i);
        i += 1;
        final horizontal = command == 'h' ? current.dx + x : x;
        current = Offset(horizontal, current.dy);
        path.lineTo(current.dx, current.dy);
      case 'V':
        final y = _number(tokens, i);
        i += 1;
        final vertical = command == 'v' ? current.dy + y : y;
        current = Offset(current.dx, vertical);
        path.lineTo(current.dx, current.dy);
      case 'C':
        final c1 = absolute(_number(tokens, i), _number(tokens, i + 1));
        final c2 = absolute(_number(tokens, i + 2), _number(tokens, i + 3));
        current = absolute(_number(tokens, i + 4), _number(tokens, i + 5));
        i += 6;
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, current.dx, current.dy);
        lastControl = c2;
      case 'S':
        final reflected =
            lastCommand.toUpperCase() == 'C' || lastCommand.toUpperCase() == 'S'
                ? current * 2 - lastControl
                : current;
        final c2 = absolute(_number(tokens, i), _number(tokens, i + 1));
        current = absolute(_number(tokens, i + 2), _number(tokens, i + 3));
        i += 4;
        path.cubicTo(
          reflected.dx,
          reflected.dy,
          c2.dx,
          c2.dy,
          current.dx,
          current.dy,
        );
        lastControl = c2;
      case 'Q':
        final c = absolute(_number(tokens, i), _number(tokens, i + 1));
        current = absolute(_number(tokens, i + 2), _number(tokens, i + 3));
        i += 4;
        path.quadraticBezierTo(c.dx, c.dy, current.dx, current.dy);
        lastControl = c;
      case 'T':
        final reflected =
            lastCommand.toUpperCase() == 'Q' || lastCommand.toUpperCase() == 'T'
                ? current * 2 - lastControl
                : current;
        current = absolute(_number(tokens, i), _number(tokens, i + 1));
        i += 2;
        path.quadraticBezierTo(
          reflected.dx,
          reflected.dy,
          current.dx,
          current.dy,
        );
        lastControl = reflected;
      case 'A':
        final rx = _number(tokens, i);
        final ry = _number(tokens, i + 1);
        final largeArc = _number(tokens, i + 3) != 0;
        final clockwise = _number(tokens, i + 4) != 0;
        final target = absolute(_number(tokens, i + 5), _number(tokens, i + 6));
        i += 7;
        if (rx == 0 || ry == 0) {
          path.lineTo(target.dx, target.dy);
        } else {
          path.arcToPoint(
            target,
            radius: Radius.elliptical(rx.abs(), ry.abs()),
            largeArc: largeArc,
            clockwise: clockwise,
          );
        }
        current = target;
      default:
        while (i < tokens.length && tokens[i] is double) {
          i++;
        }
    }
    lastCommand = command;
  }
  return path;
}

double _number(List<Object?> tokens, int index) =>
    index < tokens.length ? tokens[index] as double : 0;

final RegExp _letter = RegExp('[A-Za-z]');
final RegExp _separator = RegExp(r'[\s,]');

/// Numbers stay doubles and commands stay strings, in one flat token stream.
List<Object> _tokenize(String data) {
  final out = <Object>[];
  final buffer = StringBuffer();

  void flush() {
    if (buffer.isEmpty) return;
    out.add(double.parse(buffer.toString()));
    buffer.clear();
  }

  for (var i = 0; i < data.length; i++) {
    final char = data[i];
    if (_letter.hasMatch(char)) {
      flush();
      out.add(char);
    } else if (char == '-' || char == '+') {
      flush();
      buffer.write(char);
    } else if (char == '.' || _isDigit(char)) {
      buffer.write(char);
    } else if (_separator.hasMatch(char)) {
      flush();
    }
  }
  flush();
  return out;
}

bool _isDigit(String char) {
  final code = char.codeUnitAt(0);
  return code >= 0x30 && code <= 0x39;
}
