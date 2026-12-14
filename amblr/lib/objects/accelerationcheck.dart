import 'dart:math' as math;

class Accelcheck {
  Accelcheck({
    this.movementThreshold = 0.8,
    this.stillnessDuration = const Duration(seconds: 2),
  });

  final double movementThreshold;
  final Duration stillnessDuration;

  double? _previousMagnitude;
  DateTime _lastMovement = DateTime.now();

  bool _isStill = true;

  void accelUpdate(double x, double y, double z) {
    final magnitude = math.sqrt(x * x + y * y + z * z);

    if (_previousMagnitude != null) {
      final change = (magnitude - _previousMagnitude!).abs();

      if (change > movementThreshold) {
        _lastMovement = DateTime.now();
        _isStill = false;
      }
    }

    _previousMagnitude = magnitude;

    if (DateTime.now().difference(_lastMovement) >= stillnessDuration) {
      _isStill = true;
    }
  }

  bool isStill() => _isStill;

  void reset() {
    _previousMagnitude = null;
    _lastMovement = DateTime.now();
    _isStill = true;
  }
}