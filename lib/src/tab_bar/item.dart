import 'package:flutter/widgets.dart';

import '../glass.dart' show GlassMenuItem;
import 'tab_bar.dart';

/// Builds a custom tab widget. [selected] is true while the tab is drawn in
/// the selected layer, and [fold] runs from 0 (expanded) to 1 (minimized into
/// a circle) so the widget can drop or fade extras as the bar folds.
typedef GlassTabWidgetBuilder = Widget Function(
  BuildContext context,
  Color color,
  bool selected,
  double fold,
);

/// A tab in a [GlassTabBar]: its icon, label and badge, and colors of its
/// own where they should differ from the bar's ([GlassTabBar.selectedColor]
/// and the others).
@immutable
class GlassTabItem {
  /// A tab showing [icon] (and [selectedIcon] while selected) over its
  /// [label].
  const GlassTabItem({
    this.icon = const SizedBox.shrink(),
    this.selectedIcon,
    this.builder,
    required this.label,
    this.badge,
    this.badgeColor,
    this.selectedColor,
    this.unselectedColor,
    this.tintIcon = true,
    this.menuItems,
  });

  /// Drawn centered 24pt below the top of the bar (or centered vertically
  /// when [GlassTabBar.showLabels] is false), as UIKit centers a tab's
  /// symbol: an [Icon], an SVG, an image, any widget. The bar uses it as UIKit
  /// uses a template image, for its shape only, and colors it itself. For an
  /// icon that should keep its own colors, turn off [tintIcon].
  final Widget icon;

  /// The icon while the tab is selected (for example, a filled variant), as
  /// `UITabBarItem.selectedImage`. Defaults to [icon].
  final Widget? selectedIcon;

  /// Builds the tab's widget in place of [icon] / [selectedIcon], with access
  /// to the resolved [Color], whether the tab is selected, and the bar's fold
  /// progress (0 expanded, 1 minimized).
  final GlassTabWidgetBuilder? builder;

  /// Shown under the icon (unless [GlassTabBar.showLabels] is false), and
  /// read by screen readers.
  final String label;

  /// A badge at the icon's top trailing corner, as `UITabBarItem.badgeValue`:
  /// a count or a short word. None when null.
  final String? badge;

  /// This tab's badge color, instead of [GlassTabBar.badgeColor].
  final Color? badgeColor;

  /// This tab's [GlassTabBar.selectedColor].
  final Color? selectedColor;

  /// This tab's [GlassTabBar.unselectedColor].
  final Color? unselectedColor;

  /// Whether the bar colors the icon. Turn it off for icons with colors of
  /// their own, such as a profile photo: they are drawn as they are, as
  /// UIKit draws images in their original rendering mode.
  final bool tintIcon;

  /// Optional menu items shown when this tab is pressed while selected, or
  /// when the lens is dragged onto it and held.
  final List<GlassMenuItem>? menuItems;
}
