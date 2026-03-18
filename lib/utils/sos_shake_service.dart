import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// SOS Shake Service — detects vigorous phone shake and triggers crisis dialog.
class SosShakeService {
  static const double _shakeThreshold = 15.0;
  static const int _shakeCooldownMs = 5000;

  StreamSubscription<AccelerometerEvent>? _subscription;
  DateTime _lastShake = DateTime(2000);
  VoidCallback? onShakeDetected;

  void start({required VoidCallback onShake}) {
    onShakeDetected = onShake;
    _subscription = accelerometerEventStream().listen((event) {
      final magnitude = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );
      if (magnitude > _shakeThreshold) {
        final now = DateTime.now();
        if (now.difference(_lastShake).inMilliseconds > _shakeCooldownMs) {
          _lastShake = now;
          onShakeDetected?.call();
        }
      }
    });
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
  }
}
