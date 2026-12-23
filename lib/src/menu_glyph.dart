import 'package:flutter/widgets.dart';

/// The glyphs of Liquidum's menus (UIKit's SF Symbols, drawn): the checkmark,
/// and the chevrons of a submenu.
enum MenuGlyph { check, chevron, chevronDown }

class MenuGlyphPainter extends CustomPainter {
  const MenuGlyphPainter(this.glyph, this.color);

  final MenuGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // UIKit's glyphs (SF Symbols, subheadline semibold small): strokes of
    // about 1.6pt for the checkmark and 1.8pt for the chevron.
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = glyph == MenuGlyph.check ? 1.6 : 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final double w = size.width, h = size.height;
    final Path path = switch (glyph) {
      MenuGlyph.check =>
        Path()
          ..moveTo(1, h * 0.56)
          ..lineTo(w * 0.36, h - 1)
          ..lineTo(w - 1, 1),
      MenuGlyph.chevron =>
        Path()
          ..moveTo(2, 1)
          ..lineTo(w - 2, h / 2)
          ..lineTo(2, h - 1),
      MenuGlyph.chevronDown =>
        Path()
          ..moveTo(1, 2)
          ..lineTo(w / 2, h - 2)
          ..lineTo(w - 1, 2),
    };
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(MenuGlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}
