/// Path data for one icon, in SVG path syntax.
class IconSpec {
  const IconSpec({this.back, this.front, this.detail, this.line});

  /// Tinted sheet behind.
  final String? back;

  /// Solid sheet in front.
  final String? front;

  /// Strokes cut out of the front sheet.
  final String? detail;

  /// Strokes in the icon colour.
  final String? line;
}
