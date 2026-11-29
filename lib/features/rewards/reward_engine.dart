import '../../core/charging.dart';

/// Healthy-charging rules (pure, unit tested).
///
/// * A session that charged at least [minGain] points and ended between 80% and 90% is a healthy unplug.
///   Ending above 90% breaks the unplug streak; ending below 80% is a top-up and is ignored.
///   Every [unplugsPerReward] consecutive healthy unplugs earn one reward.
/// * A night (01:00–05:00) during which the phone stayed on the charger is an "overnight" night.
///   Every other night since the first recorded session extends the night streak;
///   every [nightsPerReward] consecutive nights earn one reward.
class RewardRules {
  static const minGain = 3;
  static const unplugsPerReward = 3;
  static const nightsPerReward = 7;
  static const healthyLow = 80;
  static const healthyHigh = 90;
}

class WeekStats {
  const WeekStats({this.sessions = 0, this.healthyUnplugs = 0, this.overnightNights = 0, this.goodNights = 0});

  final int sessions;
  final int healthyUnplugs;
  final int overnightNights;
  final int goodNights;
}

class RewardState {
  const RewardState({
    this.healthyUnplugs = 0,
    this.unplugStreak = 0,
    this.nightStreak = 0,
    this.bestNightStreak = 0,
    this.rewardsEarned = 0,
    this.week = const WeekStats(),
  });

  /// All-time healthy unplugs.
  final int healthyUnplugs;

  /// Current run of consecutive healthy unplugs.
  final int unplugStreak;

  /// Consecutive nights (up to last night) without overnight charging.
  final int nightStreak;
  final int bestNightStreak;
  final int rewardsEarned;
  final WeekStats week;

  /// Healthy unplugs done towards the next reward (0..unplugsPerReward-1).
  int get unplugProgress => unplugStreak % RewardRules.unplugsPerReward;

  /// Nights done towards the next night reward.
  int get nightProgress => nightStreak % RewardRules.nightsPerReward;
}

bool isHealthyUnplug(ChargeSession s) =>
    s.endLevel - s.startLevel >= RewardRules.minGain &&
    s.endLevel >= RewardRules.healthyLow &&
    s.endLevel <= RewardRules.healthyHigh;

bool _breaksStreak(ChargeSession s) =>
    s.endLevel - s.startLevel >= RewardRules.minGain && s.endLevel > RewardRules.healthyHigh;

/// True when the phone was plugged in for the whole 01:00–05:00 window of the night starting on [day].
bool _overnight(List<ChargeSession> sessions, DateTime day) {
  final from = DateTime(day.year, day.month, day.day, 1);
  final to = DateTime(day.year, day.month, day.day, 5);
  return sessions.any((s) => !s.start.isAfter(from) && !s.end.isBefore(to));
}

RewardState evaluateRewards(List<ChargeSession> input, DateTime now) {
  if (input.isEmpty) return const RewardState();
  final sessions = [...input]..sort((a, b) => a.start.compareTo(b.start));

  var healthy = 0, streak = 0, rewards = 0;
  for (final s in sessions) {
    if (isHealthyUnplug(s)) {
      healthy++;
      streak++;
      if (streak % RewardRules.unplugsPerReward == 0) rewards++;
    } else if (_breaksStreak(s)) {
      streak = 0;
    }
  }

  // Nights: the night of date D is 01:00–05:00 on D. Evaluate from the day after the first session
  // up to and including today if it is already past 05:00.
  final first = sessions.first.start;
  var day = DateTime(first.year, first.month, first.day).add(const Duration(days: 1));
  final today = DateTime(now.year, now.month, now.day);
  final lastNight = now.hour >= 5 ? today : today.subtract(const Duration(days: 1));
  var nights = 0, best = 0;
  final weekStart = today.subtract(const Duration(days: 7));
  var weekGood = 0, weekOver = 0;
  while (!day.isAfter(lastNight)) {
    final over = _overnight(sessions, day);
    if (over) {
      nights = 0;
    } else {
      nights++;
      if (nights > best) best = nights;
      if (nights % RewardRules.nightsPerReward == 0) rewards++;
    }
    if (day.isAfter(weekStart)) {
      over ? weekOver++ : weekGood++;
    }
    day = day.add(const Duration(days: 1));
  }

  final recent = sessions.where((s) => s.end.isAfter(now.subtract(const Duration(days: 7)))).toList();
  return RewardState(
    healthyUnplugs: healthy,
    unplugStreak: streak,
    nightStreak: nights,
    bestNightStreak: best,
    rewardsEarned: rewards,
    week: WeekStats(
      sessions: recent.length,
      healthyUnplugs: recent.where(isHealthyUnplug).length,
      overnightNights: weekOver,
      goodNights: weekGood,
    ),
  );
}
