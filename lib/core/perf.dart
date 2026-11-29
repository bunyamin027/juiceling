import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Render quality: 1 = full, 0.5 = reduced (Low Power Mode or sustained slow frames).
class Perf {
  static final quality = ValueNotifier<double>(1);
  static bool _saver = false;

  /// Set by the Low Power recipe intent.
  static bool get forceLow => _forceLow;
  static set forceLow(bool v) {
    _forceLow = v;
    _apply();
  }

  static bool _forceLow = false;
  static bool _slow = false;
  static int _slowFrames = 0;
  static int _frames = 0;

  static void _apply() => quality.value = (_saver || _slow || _forceLow) ? 0.5 : 1.0;

  static Future<void> start() async {
    final battery = Battery();
    Future<void> check() async {
      try {
        _saver = await battery.isInBatterySaveMode;
      } catch (_) {
        _saver = false;
      }
      _apply();
    }

    await check();
    Timer.periodic(const Duration(seconds: 30), (_) => check());

    // Proxy for thermal throttling: frames slower than the 30 fps budget.
    SchedulerBinding.instance.addTimingsCallback((List<FrameTiming> timings) {
      for (final t in timings) {
        _frames++;
        if (t.totalSpan.inMilliseconds > 33) _slowFrames++;
      }
      if (_frames >= 90) {
        final ratio = _slowFrames / _frames;
        if (ratio > 0.3) _slow = true;
        if (ratio < 0.05) _slow = false;
        _frames = 0;
        _slowFrames = 0;
        _apply();
      }
    });
  }
}
