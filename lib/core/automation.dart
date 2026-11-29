import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Actions that native code (iOS App Intents, Android power service) asks the app to run.
enum AutomationAction { showCharging, nextWorld, lowPower }

/// Bridge to the native automation pieces.
class Automation {
  static const _channel = MethodChannel('juiceling/automation');
  static final _actions = StreamController<AutomationAction>.broadcast();

  static Stream<AutomationAction> get actions => _actions.stream;

  static AutomationAction? _parse(Object? v) => switch (v) {
        'charging' => AutomationAction.showCharging,
        'next_world' => AutomationAction.nextWorld,
        'low_power' => AutomationAction.lowPower,
        _ => null,
      };

  static void init() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'action') {
        final a = _parse(call.arguments);
        if (a != null) _actions.add(a);
      }
      return null;
    });
  }

  /// Action stored by native code before Flutter was ready (cold start from a shortcut or the service).
  static Future<AutomationAction?> takePending() async {
    try {
      return _parse(await _channel.invokeMethod<String>('takePending'));
    } catch (_) {
      return null;
    }
  }

  // ---- Android only ----
  static Future<void> setAutoStart(bool on) async {
    if (!Platform.isAndroid) return;
    if (on) {
      await FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
    try {
      await _channel.invokeMethod(on ? 'startService' : 'stopService');
    } catch (_) {}
  }

  static Future<bool> canDrawOverlays() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('canDrawOverlays') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestOverlay() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('requestOverlay');
    } catch (_) {}
  }
}
