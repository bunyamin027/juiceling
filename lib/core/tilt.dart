import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Smoothed device tilt. dx: right side down = +, dy: face up = +. Range -1..1.
class Tilt {
  static final value = ValueNotifier<Offset>(Offset.zero);
  static StreamSubscription<AccelerometerEvent>? _sub;

  static void start() {
    _sub ??= accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval).listen(
      (e) {
        final target = Offset(
          (-e.x / 9.8).clamp(-1.0, 1.0),
          (e.z / 9.8 - 0.5).clamp(-1.0, 1.0),
        );
        value.value = Offset.lerp(value.value, target, 0.15)!;
      },
      onError: (_) {},
      cancelOnError: true,
    );
  }
}
