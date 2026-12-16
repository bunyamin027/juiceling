import 'dart:async';
import 'analytics.dart';
import 'dart:convert';

import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One plug-in → unplug period, stored on device (used by healthy-charging rewards).
class ChargeSession {
  ChargeSession(this.start, this.end, this.startLevel, this.endLevel);

  final DateTime start;
  final DateTime end;
  final int startLevel;
  final int endLevel;

  Duration get duration => end.difference(start);

  Map<String, dynamic> toJson() =>
      {'s': start.millisecondsSinceEpoch, 'e': end.millisecondsSinceEpoch, 'sl': startLevel, 'el': endLevel};

  static ChargeSession fromJson(Map<String, dynamic> j) => ChargeSession(
        DateTime.fromMillisecondsSinceEpoch(j['s'] as int),
        DateTime.fromMillisecondsSinceEpoch(j['e'] as int),
        j['sl'] as int,
        j['el'] as int,
      );
}

/// Battery level, charging state, time-to-full estimate and session log.
class Charging extends ChangeNotifier {
  Charging._();
  static final instance = Charging._();

  final _battery = Battery();
  final _plugged = StreamController<bool>.broadcast();
  final _sessionSaved = StreamController<void>.broadcast();

  /// Emits after a finished session has been stored.
  Stream<void> get sessionSaved => _sessionSaved.stream;

  int level = 0;
  BatteryState state = BatteryState.unknown;
  final _samples = <(DateTime, int)>[];
  DateTime? _sessionStart;
  int _sessionStartLevel = 0;
  bool _started = false;

  static void log(String m) => debugPrint('JUICE $m');

  /// When the charger was last connected (null until the first plug-in this run).
  DateTime? pluggedAt;

  /// The plug-in session in which the user closed the show; it is not reopened until the next plug-in.
  DateTime? dismissedFor;

  /// Whether the show should open when the app comes to the foreground.
  bool get wantsShow => isCharging && (dismissedFor == null || dismissedFor != pluggedAt);

  bool get isCharging =>
      state == BatteryState.charging || state == BatteryState.full || state == BatteryState.connectedNotCharging;
  bool get isFull => state == BatteryState.full || (isCharging && level >= 100);

  /// Emits true when the charger is connected, false when removed.
  Stream<bool> get plugged => _plugged.stream;

  /// Estimated time until 100%, from the measured rate (falls back to ~1%/min).
  Duration? get timeToFull => timeTo(100);

  /// Estimated time until [target] percent while charging (null when not charging or already there).
  Duration? timeTo(int target) {
    if (!isCharging || level >= target) return null;
    // Fallback is deliberately slow; whole-percent readings over a short window overestimate the rate.
    double perMinute = 0.6;
    if (_samples.length >= 2) {
      final first = _samples.first, last = _samples.last;
      final minutes = last.$1.difference(first.$1).inSeconds / 60;
      final gained = last.$2 - first.$2;
      if (minutes >= 5 && gained >= 3) perMinute = (gained - 1) / minutes;
    }
    // Charging slows down above 80%.
    final fast = (target.clamp(0, 80) - level).clamp(0, 100) / perMinute;
    final slow = (target - level.clamp(80, 100)).clamp(0, 100) / (perMinute * 0.5);
    return Duration(minutes: (fast + slow).round().clamp(1, 24 * 60));
  }

  Future<void> start() async {
    if (_started) return;
    _started = true;
    await _refreshLevel();
    state = await _readState();
    log('start state=${state.name} level=$level');
    if (isCharging) {
      pluggedAt = DateTime.now();
      _beginSession();
    }
    _battery.onBatteryStateChanged.listen(_onState, onError: (_) {});
    Timer.periodic(const Duration(seconds: 30), (_) => _refreshLevel());
    notifyListeners();
  }

  /// Re-reads the battery state now (e.g. when the app returns to the foreground,
  /// because state-change events may not arrive while iOS keeps the app suspended).
  Future<void> refresh() async {
    final s = await _readState();
    log('refresh state=${s.name} was=${state.name}');
    if (s != state) {
      _onState(s);
      return;
    }
    await _refreshLevel();
  }

  /// iOS answers "unknown" right after battery monitoring is switched on; ask again briefly.
  Future<BatteryState> _readState() async {
    var s = BatteryState.unknown;
    for (var i = 0; i < 6; i++) {
      try {
        s = await _battery.batteryState;
      } catch (_) {}
      if (s != BatteryState.unknown) return s;
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    return s;
  }

  Future<void> _refreshLevel() async {
    try {
      level = await _battery.batteryLevel;
    } catch (_) {
      return;
    }
    if (isCharging) {
      _samples.add((DateTime.now(), level));
      if (_samples.length > 40) _samples.removeAt(0);
    }
    notifyListeners();
  }

  void _onState(BatteryState s) {
    final was = isCharging;
    state = s;
    final now = isCharging;
    if (now && !was) {
      pluggedAt = DateTime.now();
      _beginSession();
      _plugged.add(true);
    } else if (!now && was) {
      _endSession();
      _plugged.add(false);
    }
    _refreshLevel();
  }

  void _beginSession() {
    _sessionStart = DateTime.now();
    _sessionStartLevel = level;
    _samples
      ..clear()
      ..add((DateTime.now(), level));
  }

  Future<void> _endSession() async {
    final start = _sessionStart;
    _sessionStart = null;
    if (start == null) return;
    final s = ChargeSession(start, DateTime.now(), _sessionStartLevel, level);
    if (s.duration.inSeconds < 30) return;
    final p = await SharedPreferences.getInstance();
    final list = p.getStringList('sessions') ?? [];
    list.add(jsonEncode(s.toJson()));
    if (list.length > 400) list.removeRange(0, list.length - 400);
    await p.setStringList('sessions', list);
    _sessionSaved.add(null);
    Analytics.chargeSession(s.startLevel, s.endLevel, s.duration.inMinutes);
  }

  /// Adds a session directly (debug tools and tests of the reward flow).
  static Future<void> addSession(ChargeSession s) async {
    final p = await SharedPreferences.getInstance();
    final list = p.getStringList('sessions') ?? [];
    list.add(jsonEncode(s.toJson()));
    await p.setStringList('sessions', list);
    instance._sessionSaved.add(null);
  }

  static Future<List<ChargeSession>> sessions() async {
    final p = await SharedPreferences.getInstance();
    return [
      for (final e in p.getStringList('sessions') ?? <String>[])
        ChargeSession.fromJson(jsonDecode(e) as Map<String, dynamic>),
    ];
  }
}
