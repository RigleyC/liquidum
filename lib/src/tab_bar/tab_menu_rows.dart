import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../glass.dart' show GlassMenuItem;
import '../menu_glyph.dart';
import 'spring.dart';

/// The rows of a tab's menu, shared by the morph and the docked popover. One
/// highlight slides to the row under the finger and fades in and out on
/// [GlassSpring]s, so it stays while the menu closes and fades with it.
class TabMenuRows extends StatefulWidget {
  const TabMenuRows({
    super.key,
    required this.items,
    required this.hovered,
    required this.ink,
    required this.highlight,
    required this.textStyle,
    required this.rowHeight,
    required this.padding,
    required this.onHover,
    required this.onPick,
  });

  final List<GlassMenuItem> items;

  /// The row under the finger, or -1.
  final int hovered;
  final Color ink;
  final Color highlight;
  final TextStyle textStyle;
  final double rowHeight;

  /// The panel's padding, around the rows.
  final double padding;
  final ValueChanged<int> onHover;
  final ValueChanged<int> onPick;

  @override
  State<TabMenuRows> createState() => _TabMenuRowsState();
}

class _TabMenuRowsState extends State<TabMenuRows>
    with SingleTickerProviderStateMixin {
  static const double _rowPadding = 14;
  static const double _iconWidth = 28;
  static const double _iconGap = 14;
  static const double _highlightRadius = 20;

  late final Ticker _ticker = createTicker(_tick);
  Duration? _last;
  final GlassSpring _slide = GlassSpring(response: 0.30, dampingRatio: 0.9);
  final GlassSpring _fade = GlassSpring(response: 0.20, dampingRatio: 1.0);
  final ValueNotifier<int> _repaint = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _aim(widget.hovered, snap: true);
  }

  @override
  void didUpdateWidget(TabMenuRows oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hovered != oldWidget.hovered) {
      _aim(widget.hovered, snap: false);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _repaint.dispose();
    super.dispose();
  }

  // Aims the highlight at [row] (none: it fades out where it is). It starts
  // from its last row when it is shown, and at a new row when it was hidden.
  void _aim(int row, {required bool snap}) {
    _fade.target = row >= 0 ? 1 : 0;
    if (row >= 0) {
      final double top = row * widget.rowHeight;
      if (snap || _fade.value < 0.01) {
        _slide.snap(top);
      } else {
        _slide.target = top;
      }
    }
    if (!_slide.isSettled || !_fade.isSettled) {
      _start();
    }
  }

  void _start() {
    _last = null;
    if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final Duration? last = _last;
    _last = elapsed;
    if (last != null) {
      final double dt = (elapsed - last).inMicroseconds / 1e6;
      _slide.step(dt);
      _fade.step(dt);
    }
    _repaint.value++;
    if (_slide.isSettled && _fade.isSettled) {
      _slide.snap(_slide.target);
      _fade.snap(_fade.target);
      _ticker.stop();
      _last = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<GlassMenuItem> items = widget.items;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: widget.padding,
        vertical: widget.padding,
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: widget.rowHeight,
            child: ValueListenableBuilder<int>(
              valueListenable: _repaint,
              builder: (BuildContext context, int _, Widget? child) {
                final double alpha = _fade.value.clamp(0.0, 1.0);
                if (alpha <= 0) {
                  return const SizedBox.shrink();
                }
                return Transform.translate(
                  offset: Offset(0, _slide.value),
                  child: Opacity(
                    opacity: alpha,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: widget.highlight,
                        borderRadius: BorderRadius.circular(_highlightRadius),
                      ),
                      child: SizedBox.expand(),
                    ),
                  ),
                );
              },
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (var i = 0; i < items.length; i++)
                _row(context, i, items[i]),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, int i, GlassMenuItem item) {
    final TextStyle style = widget.textStyle.copyWith(
      fontWeight: item.selected ? FontWeight.w600 : widget.textStyle.fontWeight,
    );
    final Color ink = widget.ink;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => widget.onHover(i),
      onTapUp: (_) => widget.onPick(i),
      onTapCancel: () => widget.onHover(-1),
      child: Semantics(
        button: true,
        selected: item.selected,
        label: item.label ?? '',
        child: SizedBox(
          height: widget.rowHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _rowPadding),
            child: Row(
              children: <Widget>[
                if (item.leading != null || item.icon != null) ...<Widget>[
                  SizedBox(
                    width: _iconWidth,
                    child: Center(
                      child: IconTheme.merge(
                        data: IconThemeData(color: ink, size: 20),
                        child:
                            item.leading ??
                            Icon(item.icon, size: 20, color: ink),
                      ),
                    ),
                  ),
                  const SizedBox(width: _iconGap),
                ],
                Expanded(
                  child: Text(
                    item.label ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
                ),
                if (item.selected) ...<Widget>[
                  const SizedBox(width: _iconGap),
                  CustomPaint(
                    size: const Size(13.33, 12.33),
                    painter: MenuGlyphPainter(MenuGlyph.check, ink),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
