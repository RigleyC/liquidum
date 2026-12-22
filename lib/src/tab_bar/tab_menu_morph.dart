import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Two-spring morph for a tab bar capsule turning into its menu and back:
/// - One height spring drives the glass height and everything derived from
///   [progress] (glyph crossfade/blur, row crossfade/blur, and size). Closing
///   mid-open turns the same spring back from its current height and velocity.
/// - A second pinch spring narrows the glass along the bar as the menu opens
///   or closes, then lets it back out smoothly.
class TabMenuMorph extends ChangeNotifier {
  static const double pinchOpen = 0.20;
  static const double pinchClose = 0.18;

  static const double _step = 1.0 / 480.0;
  static const double _maxStep = 0.05;
  static const double _heightRest = 0.03;
  static const double _pinchRest = 0.0001;

  static final _SpringSpec _openSpring = _SpringSpec.response(0.35, 0.72);
  static final _SpringSpec _closeSpring = _SpringSpec.response(0.28, 0.94);
  static final _SpringSpec _pinchOpenSpring = _SpringSpec.response(0.50, 1.00);
  static final _SpringSpec _pinchCloseSpring = _SpringSpec.response(0.36, 1.00);

  double height = 0;
  double _velocity = 0;
  double _target = 0;
  double _stiffness = 0;
  double _damping = 0;

  double pinch = 0;
  double _pinchVelocity = 0;
  double _pinchStiffness = 0;
  double _pinchDamping = 0;

  bool running = false;

  void rest(double height, {bool notify = true}) {
    this.height = height;
    _target = height;
    _velocity = 0;
    pinch = 0;
    _pinchVelocity = 0;
    running = false;
    if (notify) notifyListeners();
  }

  void open(double menuHeight) {
    final omega = _strike(_pinchOpenSpring);
    _pinchVelocity = pinchOpen * omega * math.e;
    _start(menuHeight, _openSpring);
    notifyListeners();
  }

  /// Folds back to [barHeight]. A glass still drawn in from its opening is not
  /// struck twice as hard.
  void close(double barHeight) {
    final omega = _strike(_pinchCloseSpring);
    final headroom = math.max(0.0, 1.0 - pinch / pinchClose);
    _pinchVelocity = math.max(
      _pinchVelocity,
      pinchClose * omega * math.e * headroom,
    );
    _start(barHeight, _closeSpring);
    notifyListeners();
  }

  double _strike(_SpringSpec spec) {
    _pinchStiffness = spec.stiffness;
    _pinchDamping = spec.damping;
    return spec.omega;
  }

  void _start(double to, _SpringSpec spec) {
    _target = to;
    _stiffness = spec.stiffness;
    _damping = spec.damping;
    running = true;
  }

  /// Steps both springs by [seconds]; returns true once both have settled.
  bool step(double seconds) {
    var remaining = seconds.clamp(0.0, _maxStep);
    while (remaining > 0) {
      final dt = math.min(_step, remaining);
      _velocity +=
          (-_stiffness * (height - _target) - _damping * _velocity) * dt;
      height += _velocity * dt;
      if (_pinchStiffness > 0) {
        _pinchVelocity +=
            (-_pinchStiffness * pinch - _pinchDamping * _pinchVelocity) * dt;
        pinch += _pinchVelocity * dt;
      }
      remaining -= dt;
    }
    final heightSettled =
        (height - _target).abs() < _heightRest &&
        _velocity.abs() < _heightRest * 10;
    final pinchSettled =
        pinch.abs() < _pinchRest && _pinchVelocity.abs() < _pinchRest * 10;
    if (heightSettled) {
      height = _target;
      _velocity = 0;
    }
    if (pinchSettled) {
      pinch = 0;
      _pinchVelocity = 0;
    }
    if (heightSettled && pinchSettled) running = false;
    notifyListeners();
    return !running;
  }

  /// Finishes immediately (used when reduced motion is enabled).
  void finish() {
    height = _target;
    _velocity = 0;
    pinch = 0;
    _pinchVelocity = 0;
    running = false;
    notifyListeners();
  }

  double progress(double barHeight, double menuHeight) {
    final span = menuHeight - barHeight;
    return span > 0 ? ((height - barHeight) / span).clamp(0.0, 1.0) : 0.0;
  }

  double get majorScale => 1.0 - math.max(pinch, 0.0);

  static double tabsOpacity(double progress) =>
      1.0 - _smoothstep(0.0, 0.6, progress);

  static double rowsOpacity(double progress) => _smoothstep(0.2, 0.9, progress);

  static double _smoothstep(double edge0, double edge1, double x) {
    final t = ((x - edge0) / (edge1 - edge0)).clamp(0.0, 1.0);
    return t * t * (3.0 - 2.0 * t);
  }
}

class _SpringSpec {
  _SpringSpec.response(double response, double dampingRatio)
    : omega = 2.0 * math.pi / response,
      stiffness = math.pow(2.0 * math.pi / response, 2).toDouble(),
      damping = 2.0 * dampingRatio * (2.0 * math.pi / response);

  final double omega;
  final double stiffness;
  final double damping;
}
