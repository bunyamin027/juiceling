import 'package:flutter/foundation.dart';
import 'analytics.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/rewards/rewards.dart';
import '../worlds/presets.dart';
import '../worlds/world.dart';

/// Small persisted settings, exposed as notifiers.
class AppPrefs {
  static SharedPreferences? _p;

  static final selectedWorld = ValueNotifier<String>('');
  static final dimMinutes = ValueNotifier<int>(3);
  static final autoStart = ValueNotifier<bool>(false);
  static final liveActivity = ValueNotifier<bool>(false);
  static final alert80 = ValueNotifier<bool>(false);
  static final weeklySummary = ValueNotifier<bool>(true);
  static final onboarded = ValueNotifier<bool>(false);

  /// Language code chosen in Settings; empty = follow the system.
  static final locale = ValueNotifier<String>('');
  static bool reviewAsked = false;

  /// The charging world; falls back to a free world when the chosen one is locked.
  static WorldPreset get world {
    final w = worldById(selectedWorld.value);
    return Rewards.instance.isOpen(w) ? w : kFreeWorlds.first;
  }

  static Future<void> load() async {
    final p = _p = await SharedPreferences.getInstance();
    final fallback = kWorlds.firstWhere((w) => w.engine == Engine.geometry).id;
    selectedWorld.value = p.getString('world') ?? fallback;
    dimMinutes.value = p.getInt('dim_minutes') ?? 3;
    autoStart.value = p.getBool('auto_start') ?? false;
    liveActivity.value = p.getBool('live_activity') ?? false;
    alert80.value = p.getBool('alert_80') ?? false;
    weeklySummary.value = p.getBool('weekly_summary') ?? true;
    onboarded.value = p.getBool('onboarded') ?? false;
    reviewAsked = p.getBool('review_asked') ?? false;
    selectedWorld.addListener(() {
      _p?.setString('world', selectedWorld.value);
      Analytics.worldSelect(selectedWorld.value);
    });
    dimMinutes.addListener(() => _p?.setInt('dim_minutes', dimMinutes.value));
    autoStart.addListener(() => _p?.setBool('auto_start', autoStart.value));
    liveActivity.addListener(() => _p?.setBool('live_activity', liveActivity.value));
    alert80.addListener(() => _p?.setBool('alert_80', alert80.value));
    weeklySummary.addListener(() => _p?.setBool('weekly_summary', weeklySummary.value));
    locale.value = p.getString('locale') ?? '';
    locale.addListener(() => _p?.setString('locale', locale.value));
    onboarded.addListener(() => _p?.setBool('onboarded', onboarded.value));
  }

  static Future<void> markReviewAsked() async {
    reviewAsked = true;
    await _p?.setBool('review_asked', true);
  }

  /// Next unlocked world after the selected one (used by the "Change World" intent).
  static void selectNextWorld() {
    final open = kWorlds.where(Rewards.instance.isOpen).toList();
    final i = open.indexWhere((w) => w.id == selectedWorld.value);
    selectedWorld.value = open[(i + 1) % open.length].id;
  }
}
