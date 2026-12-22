import 'package:flutter/foundation.dart' show immutable;

/// How a [GlassTabBar] responds to touch and motion.
///
/// Defaults match UIKit's iOS 26.5 measurements (`GlassTabBarPhysics`).
@immutable
class GlassTabBarMotion {
  /// Creates a tab bar motion configuration.
  const GlassTabBarMotion({
    this.pressedScale = 1.0355,
    this.liftOutset = 8.0,
    this.stretchPerPoint = 2.77e-5,
    this.stretchPerOutsidePoint = 8.2e-5,
    this.driftPerStretch = 1.075,
    this.lensHangTime = 0.22,
    this.catchUpResponse = 0.405,
    this.catchUpDamping = 0.85,
    this.flexScale = 1.0,
    this.glowEnabled = true,
  });

  /// Scale factor applied to the platter while pressed (1.0 disables swell).
  final double pressedScale;

  /// How many points the lifted lens grows past the resting pill on each side.
  final double liftOutset;

  /// Sideways/vertical stretch factor per point the finger moves inside the bar.
  final double stretchPerPoint;

  /// Extra stretch factor per point the finger moves outside the bar.
  final double stretchPerOutsidePoint;

  /// How far the platter drifts relative to its stretch.
  final double driftPerStretch;

  /// Seconds a quick tap keeps the lens lifted after the finger leaves.
  final double lensHangTime;

  /// Spring response (seconds) when the lens catches up or settles to a tab.
  final double catchUpResponse;

  /// Spring damping ratio when the lens catches up or settles to a tab.
  final double catchUpDamping;

  /// Multiplier on the lens soft-body flex deformation (0 disables flex).
  final double flexScale;

  /// Whether the fingertip glow wash paints while the bar is pressed.
  final bool glowEnabled;

  @override
  bool operator ==(Object other) =>
      other is GlassTabBarMotion &&
      other.pressedScale == pressedScale &&
      other.liftOutset == liftOutset &&
      other.stretchPerPoint == stretchPerPoint &&
      other.stretchPerOutsidePoint == stretchPerOutsidePoint &&
      other.driftPerStretch == driftPerStretch &&
      other.lensHangTime == lensHangTime &&
      other.catchUpResponse == catchUpResponse &&
      other.catchUpDamping == catchUpDamping &&
      other.flexScale == flexScale &&
      other.glowEnabled == glowEnabled;

  @override
  int get hashCode => Object.hash(
    pressedScale,
    liftOutset,
    stretchPerPoint,
    stretchPerOutsidePoint,
    driftPerStretch,
    lensHangTime,
    catchUpResponse,
    catchUpDamping,
    flexScale,
    glowEnabled,
  );
}

/// How a tab's submenu opens from a [GlassTabBar].
enum GlassTabMenuStyle {
  /// Opens via `showGlassMenu` in the root overlay.
  overlay,

  /// Morphs the bar capsule itself vertically into the menu panel with
  /// two-spring height and pinch motion.
  morph,

  /// Keeps the tab row visible underneath and pops a rounded glass card above
  /// the pressed tab (ideal for docked bars).
  popover,
}
