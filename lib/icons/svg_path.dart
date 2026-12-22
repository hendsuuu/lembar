import 'dart:ui';

final _tokens = RegExp(r'[a-zA-Z]|[-+]?(?:\d+\.?\d*|\.\d+)');
final _cache = <String, Path>{};

/// Parses the subset of SVG path syntax used by the icon family
/// (M L H V C S Q A Z, absolute and relative) and caches the result.
Path svgPath(String data) => _cache.putIfAbsent(data, () => parseSvgPath(data));

Path parseSvgPath(String data) {
  final tokens = _tokens.allMatches(data).map((m) => m[0]!).toList();
  final path = Path();
  var i = 0;
  var x = 0.0, y = 0.0, startX = 0.0, startY = 0.0;
  var controlX = 0.0, controlY = 0.0; // last cubic control point, for S
  var command = '';

  bool isCommand(String t) => t.length == 1 && RegExp('[a-zA-Z]').hasMatch(t);
  double next() => double.parse(tokens[i++]);

  while (i < tokens.length) {
    final previous = command;
    if (isCommand(tokens[i])) {
      command = tokens[i++];
    } else if (command == 'M') {
      command = 'L';
    } else if (command == 'm') {
      command = 'l';
    }
    final relative = command == command.toLowerCase();
    final dx = relative ? x : 0.0, dy = relative ? y : 0.0;
    switch (command.toUpperCase()) {
      case 'M':
        x = next() + dx;
        y = next() + dy;
        startX = x;
        startY = y;
        path.moveTo(x, y);
      case 'L':
        x = next() + dx;
        y = next() + dy;
        path.lineTo(x, y);
      case 'H':
        x = next() + dx;
        path.lineTo(x, y);
      case 'V':
        y = next() + dy;
        path.lineTo(x, y);
      case 'C':
        final x1 = next() + dx, y1 = next() + dy;
        controlX = next() + dx;
        controlY = next() + dy;
        x = next() + dx;
        y = next() + dy;
        path.cubicTo(x1, y1, controlX, controlY, x, y);
      case 'S':
        final smooth = 'CS'.contains(previous.toUpperCase()) && previous.isNotEmpty;
        final x1 = smooth ? 2 * x - controlX : x, y1 = smooth ? 2 * y - controlY : y;
        controlX = next() + dx;
        controlY = next() + dy;
        x = next() + dx;
        y = next() + dy;
        path.cubicTo(x1, y1, controlX, controlY, x, y);
      case 'Q':
        final x1 = next() + dx, y1 = next() + dy;
        x = next() + dx;
        y = next() + dy;
        path.quadraticBezierTo(x1, y1, x, y);
      case 'A':
        final rx = next(), ry = next(), rotation = next();
        final large = next() != 0, clockwise = next() != 0;
        x = next() + dx;
        y = next() + dy;
        path.arcToPoint(
          Offset(x, y),
          radius: Radius.elliptical(rx, ry),
          rotation: rotation,
          largeArc: large,
          clockwise: clockwise,
        );
      case 'Z':
        path.close();
        x = startX;
        y = startY;
      default:
        throw FormatException('Unsupported path command "$command"', data);
    }
  }
  return path;
}
