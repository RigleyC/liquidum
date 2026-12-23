import 'dart:math' as math;

import 'tab_bar/spring.dart';

/// A popover's motion, fitted to UIKit's popover (iOS 26.5, measured: RMS
/// 0.001-0.008). Shown, it scales up from nothing and fades in on one spring,
/// while its middle comes from the arrow's tip to its place on a slightly
/// bouncier one that starts a moment later. Dismissed, it goes back into the
/// tip on stiffer, nearly critical springs (scale, opacity and middle each its
/// own). Shared by the glass popover and the tab bar's docked menu.
class PopoverMotion {
  // (omega, zeta) of each spring.
  static const (double, double) showScale = (18.0, 0.80);
  static const (double, double) showTravel = (17.0, 0.735);
  static const double travelDelay = 0.026;
  static const (double, double) hideScale = (17.6, 0.90);
  static const (double, double) hideOpacity = (16.8, 0.85);
  static const (double, double) hideTravel = (21.7, 0.95);

  static GlassSpring _spring((double, double) omegaZeta) => GlassSpring(
    response: 2 * math.pi / omegaZeta.$1,
    dampingRatio: omegaZeta.$2,
  );

  static void _configure(GlassSpring spring, (double, double) omegaZeta) =>
      spring.configure(2 * math.pi / omegaZeta.$1, omegaZeta.$2);

  /// The scale, the opacity, and how far the middle has come from the tip to
  /// its place (0 at the tip, 1 in place).
  final GlassSpring scale = _spring(showScale);
  final GlassSpring opacity = _spring(showScale);
  final GlassSpring travel = _spring(showTravel);
  double _delay = 0;

  void show() {
    _configure(scale, showScale);
    _configure(opacity, showScale);
    _configure(travel, showTravel);
    scale.target = 1;
    opacity.target = 1;
    _delay = travelDelay;
  }

  void hide() {
    _configure(scale, hideScale);
    _configure(opacity, hideOpacity);
    _configure(travel, hideTravel);
    scale.target = 0;
    opacity.target = 0;
    travel.target = 0;
    _delay = 0;
  }

  void step(double dt) {
    scale.step(dt);
    opacity.step(dt);
    if (_delay > 0) {
      _delay -= dt;
      if (_delay <= 0) {
        travel.target = 1;
        travel.step(-_delay);
        _delay = 0;
      }
    } else {
      travel.step(dt);
    }
  }

  bool get isSettled =>
      _delay <= 0 && scale.isSettled && opacity.isSettled && travel.isSettled;

  void settle() {
    // A pending travel (the open delay) is spent: the middle is in place.
    if (_delay > 0) {
      _delay = 0;
      travel.target = 1;
    }
    scale.snap(scale.target);
    opacity.snap(opacity.target);
    travel.snap(travel.target);
  }

  double get shown => opacity.value.clamp(0.0, 1.0);
}
