import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../../core/analytics.dart';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/charging.dart';
import '../../core/notifications.dart';
import '../../core/prefs.dart';
import '../../core/pro.dart';
import '../../l10n/app_localizations.dart';
import '../../worlds/presets.dart';
import '../../worlds/world.dart';
import 'reward_engine.dart';

/// Applies the healthy-charging rules: unlocks dated worlds early and schedules the reminders.
class Rewards extends ChangeNotifier {
  Rewards._();
  static final instance = Rewards._();

  RewardState state = const RewardState();

  /// Worlds opened early by rewards, in unlock order.
  final List<String> unlocked = [];

  /// Worlds opened for 24 hours by a rewarded ad (id → expiry).
  final Map<String, DateTime> adUnlocked = {};
  static const adUnlockDuration = Duration(hours: 24);

  /// Set when a refresh unlocks a new world (the app shows a celebration).
  final newReward = ValueNotifier<WorldPreset?>(null);

  DateTime? _alertAt;
  bool _started = false;

  /// Open = Pro (or one of the free worlds) and released (by date or by a reward).
  bool isOpen(WorldPreset p) => !needsPro(p) && (p.isUnlocked(DateTime.now()) || unlocked.contains(p.id));

  /// Locked behind the paywall (not merely waiting for its release date).
  bool needsPro(WorldPreset p) => !Pro.instance.unlocked && !kFreeWorlds.contains(p) && !_adActive(p);

  bool _adActive(WorldPreset p) => adUnlocked[p.id]?.isAfter(DateTime.now()) ?? false;

  /// Opens [p] for [adUnlockDuration] after a rewarded ad.
  Future<void> unlockWithAd(WorldPreset p) async {
    adUnlocked[p.id] = DateTime.now().add(adUnlockDuration);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ad_unlocked', jsonEncode({for (final e in adUnlocked.entries) e.key: e.value.toIso8601String()}));
    Analytics.rewardUnlock(p.id, 'rewarded_ad');
    notifyListeners();
  }

  List<WorldPreset> get unlockedWorlds => [for (final id in unlocked) worldById(id)];

  Future<void> start() async {
    if (_started) return;
    _started = true;
    final p = await SharedPreferences.getInstance();
    unlocked
      ..clear()
      ..addAll(p.getStringList('reward_unlocked') ?? const []);
    final ads = jsonDecode(p.getString('ad_unlocked') ?? '{}') as Map<String, dynamic>;
    final now = DateTime.now();
    adUnlocked
      ..clear()
      ..addAll({for (final e in ads.entries) e.key: DateTime.parse(e.value as String)})
      ..removeWhere((_, t) => t.isBefore(now));
    await refresh(celebrate: false);
    Charging.instance.sessionSaved.listen((_) => refresh());
    Charging.instance.addListener(_updateAlert80);
    AppPrefs.alert80.addListener(_updateAlert80);
    AppPrefs.autoStart.addListener(_updateAlert80);
    AppPrefs.weeklySummary.addListener(_scheduleWeekly);
    AppPrefs.locale.addListener(() {
      _alertAt = null;
      _updateAlert80();
      _scheduleWeekly();
    });
    _updateAlert80();
  }

  Future<void> refresh({bool celebrate = true}) async {
    state = evaluateRewards(await Charging.sessions(), DateTime.now());
    final now = DateTime.now();
    final candidates = kWorlds.where((w) => w.unlockDate != null && !w.isUnlocked(now) && !unlocked.contains(w.id)).toList()
      ..sort((a, b) => a.unlockDate!.compareTo(b.unlockDate!));
    WorldPreset? last;
    while (unlocked.length < state.rewardsEarned && candidates.isNotEmpty) {
      last = candidates.removeAt(0);
      unlocked.add(last.id);
    }
    if (last != null) {
      final p = await SharedPreferences.getInstance();
      await p.setStringList('reward_unlocked', unlocked);
      Analytics.rewardUnlock(last.id, 'healthy_charging');
      if (celebrate) newReward.value = last;
    }
    _scheduleWeekly();
    notifyListeners();
  }

  AppLocalizations get _l {
    final chosen = AppPrefs.locale.value;
    final code = chosen.isNotEmpty ? chosen : PlatformDispatcher.instance.locale.languageCode;
    final supported = AppLocalizations.supportedLocales.any((s) => s.languageCode == code);
    return lookupAppLocalizations(Locale(supported ? code : 'en'));
  }

  /// Schedules "you reached 80%" for the estimated moment; reschedules as the estimate moves.
  void _updateAlert80() {
    final c = Charging.instance;
    final eta = c.timeTo(80);
    if (!AppPrefs.alert80.value || eta == null) {
      if (_alertAt != null && (!c.isCharging || !AppPrefs.alert80.value)) {
        Notifications.cancel(Notifications.idAlert80);
        _alertAt = null;
      }
      return;
    }
    // The native charger watcher (Android) notifies at the real 80%; no estimate needed then.
    if (Platform.isAndroid && AppPrefs.autoStart.value) {
      if (_alertAt != null) Notifications.cancel(Notifications.idAlert80);
      _alertAt = null;
      return;
    }
    // Rather a little late than early: the notification says 80% is reached.
    final at = DateTime.now().add(eta * 1.1 + const Duration(minutes: 1));
    if (_alertAt != null && at.difference(_alertAt!).abs() < const Duration(minutes: 2)) return;
    _alertAt = at;
    Notifications.scheduleAt(Notifications.idAlert80, at, _l.alert80Title, _l.alert80Body, _l.notifChannel);
  }

  /// Next Sunday 19:00 local time, with this week's numbers.
  void _scheduleWeekly() {
    if (!AppPrefs.weeklySummary.value) {
      Notifications.cancel(Notifications.idWeekly);
      return;
    }
    final now = DateTime.now();
    var at = DateTime(now.year, now.month, now.day, 19).add(Duration(days: (DateTime.sunday - now.weekday) % 7));
    if (!at.isAfter(now)) at = at.add(const Duration(days: 7));
    final w = state.week;
    Notifications.scheduleAt(Notifications.idWeekly, at, _l.weeklyTitle, _l.weeklyBody(w.healthyUnplugs, w.goodNights), _l.notifChannel);
  }

  /// Debug helper: adds three healthy sessions ending now.
  Future<void> simulateHealthyStreak() async {
    final now = DateTime.now();
    for (var i = 0; i < RewardRules.unplugsPerReward; i++) {
      final end = now.subtract(Duration(minutes: 10 * (RewardRules.unplugsPerReward - i)));
      await Charging.addSession(ChargeSession(end.subtract(const Duration(minutes: 40)), end, 35, 85));
    }
  }
}
