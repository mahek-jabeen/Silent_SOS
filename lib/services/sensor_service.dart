import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

class SensorService {
  static final SensorService _instance = SensorService._internal();
  factory SensorService() => _instance;
  SensorService._internal();

  StreamSubscription<UserAccelerometerEvent>? _userAccelSub;
  StreamSubscription<AccelerometerEvent>? _accelSub;

  // Shake detection parameters
  static const double shakeThreshold = 15.0;
  static const Duration shakeWindow = Duration(milliseconds: 1500);

  // Face down detection parameters
  static const double faceDownThreshold = -7.5;
  static const Duration faceDownDuration = Duration(seconds: 5);

  // State variables
  int _shakeCount = 0;
  DateTime _windowStart = DateTime.now();
  Timer? _faceDownTimer;
  bool _isFaceDown = false;
  bool _isRunning = false;
  DateTime? _lastAccelProcess;
  DateTime? _lastOrientationProcess;

  // Callbacks
  VoidCallback? _onShakeTriple;
  VoidCallback? _onFaceDownForDuration;
  ValueChanged<bool>? _onFaceDownStatus;

  void initialize({
    required VoidCallback onShakeTriple,
    required VoidCallback onFaceDownForDuration,
    required ValueChanged<bool> onFaceDownStatus,
  }) {
    _onShakeTriple = onShakeTriple;
    _onFaceDownForDuration = onFaceDownForDuration;
    _onFaceDownStatus = onFaceDownStatus;
  }

  void start() {
    if (_isRunning) return;
    _isRunning = true;

    _userAccelSub = userAccelerometerEventStream().listen(_onUserAccel);
    _accelSub = accelerometerEventStream().listen(_onAccel);
  }

  void stop() {
    _isRunning = false;
    _userAccelSub?.cancel();
    _accelSub?.cancel();
    _faceDownTimer?.cancel();
    _faceDownTimer = null;
    _shakeCount = 0;
  }

  void dispose() {
    stop();
  }

  bool get isRunning => _isRunning;
  bool get isFaceDown => _isFaceDown;

  void _onUserAccel(UserAccelerometerEvent event) {
    // Throttle processing to ~50 Hz to reduce CPU/battery usage
    _lastAccelProcess ??= DateTime.now();
    final currentTime = DateTime.now();
    if (currentTime.difference(_lastAccelProcess!) <
        const Duration(milliseconds: 20)) {
      return;
    }
    _lastAccelProcess = currentTime;

    final magnitude =
        sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
    final now = currentTime;

    // Reset shake count if outside the time window
    if (now.difference(_windowStart) > shakeWindow) {
      _shakeCount = 0;
      _windowStart = now;
    }

    // Detect shake
    if (magnitude > shakeThreshold) {
      _shakeCount++;
      if (_shakeCount >= 3) {
        _shakeCount = 0;
        _windowStart = now;
        _onShakeTriple?.call();
      }
    }
  }

  void _onAccel(AccelerometerEvent event) {
    // Throttle orientation checks
    _lastOrientationProcess ??= DateTime.now();
    final currentTime = DateTime.now();
    if (currentTime.difference(_lastOrientationProcess!) <
        const Duration(milliseconds: 50)) {
      return;
    }
    _lastOrientationProcess = currentTime;

    // Face-down detection: gravity Z is strongly negative
    final isFaceDown = event.z < faceDownThreshold;

    if (isFaceDown != _isFaceDown) {
      _isFaceDown = isFaceDown;
      _onFaceDownStatus?.call(_isFaceDown);
    }

    // Handle face-down timer
    _faceDownTimer?.cancel();
    if (isFaceDown) {
      _faceDownTimer = Timer(faceDownDuration, () {
        if (_isFaceDown) {
          _onFaceDownForDuration?.call();
        }
      });
    }
  }

  // Utility methods for testing
  void simulateShake() {
    _onShakeTriple?.call();
  }

  void simulateFaceDown() {
    _onFaceDownForDuration?.call();
  }

  void setFaceDownStatus(bool isFaceDown) {
    _isFaceDown = isFaceDown;
    _onFaceDownStatus?.call(_isFaceDown);
  }
}
