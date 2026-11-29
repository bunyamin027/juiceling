import 'package:flutter_test/flutter_test.dart';
import 'package:juiceling/core/charging.dart';
import 'package:juiceling/features/rewards/reward_engine.dart';

/// A session on day [d] (1 = Nov 1 2026) from [h1]:00 to [h2]:00 (h2 may exceed 24 for overnight).
ChargeSession s(int d, int h1, int h2, int from, int to) {
  final base = DateTime(2026, 11, d);
  return ChargeSession(base.add(Duration(hours: h1)), base.add(Duration(hours: h2)), from, to);
}

void main() {
  final now = DateTime(2026, 11, 20, 12);

  test('no sessions, no rewards', () {
    final r = evaluateRewards([], now);
    expect(r.rewardsEarned, 0);
    expect(r.unplugStreak, 0);
  });

  test('three healthy unplugs in a row earn a reward', () {
    final r = evaluateRewards([s(18, 9, 10, 30, 85), s(18, 18, 19, 40, 82), s(19, 9, 10, 25, 88)], now);
    expect(r.healthyUnplugs, 3);
    expect(r.unplugProgress, 0);
    expect(r.rewardsEarned, 1);
  });

  test('unplugging above 90% breaks the streak; top-ups below 80% are ignored', () {
    final r = evaluateRewards([
      s(18, 9, 10, 30, 85),
      s(18, 12, 13, 50, 60), // top-up, ignored
      s(18, 18, 19, 40, 100), // breaks
      s(19, 9, 10, 25, 88),
      s(19, 18, 19, 30, 84),
    ], now);
    expect(r.healthyUnplugs, 3);
    expect(r.unplugStreak, 2);
    expect(r.unplugProgress, 2);
    expect(r.rewardsEarned, 0);
  });

  test('a session that barely charged does not count', () {
    final r = evaluateRewards([s(18, 9, 10, 83, 85)], now);
    expect(r.healthyUnplugs, 0);
  });

  test('night streak: overnight charging resets it, 7 good nights earn a reward', () {
    // First session on Nov 10 (daytime). Nights Nov 11..20 are evaluated (now = Nov 20 12:00).
    final sessions = [
      s(10, 9, 10, 30, 85),
      s(12, 23, 31, 20, 100), // Nov 12 23:00 -> Nov 13 07:00: night of Nov 13 is overnight
    ];
    final r = evaluateRewards(sessions, now);
    // Nights: 11, 12 good (2), 13 overnight (reset), 14..20 good (7).
    expect(r.nightStreak, 7);
    expect(r.bestNightStreak, 7);
    expect(r.rewardsEarned, 1);
  });

  test('weekly stats cover the last 7 days', () {
    final r = evaluateRewards([s(5, 9, 10, 30, 85), s(18, 9, 10, 30, 85), s(19, 9, 10, 30, 95)], now);
    expect(r.week.sessions, 2);
    expect(r.week.healthyUnplugs, 1);
  });
}
