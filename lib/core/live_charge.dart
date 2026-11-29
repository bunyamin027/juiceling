import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart';
import 'package:live_activities/live_activities.dart';

import 'charging.dart';
import 'prefs.dart';

const kAppGroup = 'group.com.kahramanapp.juiceling';
const _activityId = 'charging';

/// Keeps the iOS Live Activity (lock screen + Dynamic Island) and the battery widget in sync with charging.
class LiveCharge {
  static final _la = LiveActivities();
  static bool _ready = false;
  static bool _active = false;
  static bool _busy = false;
  static bool _again = false;
  static int _lastLevel = -1;
  static String _lastWorld = '';
  static bool _lastCharging = false;

  static Future<void> init() async {
    if (!Platform.isIOS) return;
    try {
      await _la.init(appGroupId: kAppGroup, requestAndroidNotificationPermission: false);
      await HomeWidget.setAppGroupId(kAppGroup);
      await _la.endAllActivities();
      _ready = true;
    } catch (e) {
      debugPrint('LiveCharge init failed: $e');
      return;
    }
    Charging.instance.addListener(_sync);
    AppPrefs.selectedWorld.addListener(_sync);
    AppPrefs.liveActivity.addListener(_sync);
    _sync();
  }

  static String _hex(Color c) => c.toARGB32().toRadixString(16).padLeft(8, '0');

  static Map<String, dynamic> _data() {
    final c = Charging.instance;
    final w = AppPrefs.world;
    final now = DateTime.now();
    final eta = c.timeToFull ?? Duration.zero;
    final level = c.level.clamp(0, 100);
    // Virtual start so that progress over [fillStart, fullAt] equals the current level now.
    final elapsedMs = eta.inMilliseconds * level / math.max(1, 100 - level);
    return {
      'level': level,
      'name': w.name,
      'accent': _hex(w.palette[3]),
      'accent2': _hex(w.palette[1]),
      'fillStart': now.millisecondsSinceEpoch - elapsedMs,
      'fullAt': now.add(eta).millisecondsSinceEpoch.toDouble(),
    };
  }

  static Future<void> _sync() async {
    if (!_ready) return;
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    try {
      final c = Charging.instance;
      final w = AppPrefs.world;
      final changed = c.level != _lastLevel || w.id != _lastWorld || c.isCharging != _lastCharging;
      _lastLevel = c.level;
      _lastWorld = w.id;
      _lastCharging = c.isCharging;

      if (changed) {
        await HomeWidget.saveWidgetData<int>('level', c.level);
        await HomeWidget.saveWidgetData<bool>('charging', c.isCharging);
        await HomeWidget.saveWidgetData<String>('name', w.name);
        await HomeWidget.saveWidgetData<String>('accent', _hex(w.palette[3]));
        await HomeWidget.saveWidgetData<String>('accent2', _hex(w.palette[1]));
        await HomeWidget.updateWidget(iOSName: 'BatteryWidget');
      }

      final foreground = WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
      final want = c.isCharging && AppPrefs.liveActivity.value;
      if (!want && _active) {
        await _la.endActivity(_activityId);
        _active = false;
      } else if (want && !_active) {
        // ActivityKit only allows starting an activity from the foreground.
        if (foreground && await _la.areActivitiesEnabled()) {
          await _la.createActivity(_activityId, _data(), iOSEnableRemoteUpdates: false, staleIn: const Duration(hours: 8));
          _active = true;
        }
      } else if (want && _active && changed) {
        await _la.updateActivity(_activityId, _data());
      }
    } catch (e) {
      debugPrint('LiveCharge sync failed: $e');
    } finally {
      _busy = false;
      if (_again) {
        _again = false;
        _sync();
      }
    }
  }

  /// Called when the app returns to the foreground (an activity can only be started then).
  static void onResumed() => _sync();
}
