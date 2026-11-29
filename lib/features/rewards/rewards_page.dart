import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/notifications.dart';
import '../../core/prefs.dart';
import '../../l10n/app_localizations.dart';
import '../../worlds/world.dart';
import '../../worlds/world_view.dart';
import '../home/world_page.dart';
import 'reward_engine.dart';
import 'rewards.dart';

const _green = Color(0xFF39E6A0);
const _blue = Color(0xFF4FC3FF);
const _violet = Color(0xFFB36BFF);

/// Healthy-charging progress, streaks, weekly numbers and early-unlocked worlds.
class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.rewardsTitle), backgroundColor: Colors.transparent),
      body: ListenableBuilder(
        listenable: Rewards.instance,
        builder: (context, _) {
          final r = Rewards.instance;
          final s = r.state;
          return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
            _Card(
              accent: _green,
              icon: Icons.battery_charging_full_rounded,
              title: l.healthyUnplugsTitle,
              hint: l.healthyUnplugsHint,
              trailing: Text(l.progressOf(s.unplugProgress, RewardRules.unplugsPerReward),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              child: Row(children: [
                for (var i = 0; i < RewardRules.unplugsPerReward; i++)
                  Expanded(child: _Pip(on: i < s.unplugProgress, color: _green, icon: Icons.bolt_rounded)),
              ]),
            ),
            _Card(
              accent: _violet,
              icon: Icons.nights_stay_rounded,
              title: l.nightsTitle,
              hint: l.nightsHint,
              trailing: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(l.nightsCount(s.nightStreak), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                Text(l.bestStreak(s.bestNightStreak), style: const TextStyle(color: Colors.white54, fontSize: 12)),
              ]),
              child: Row(children: [
                for (var i = 0; i < RewardRules.nightsPerReward; i++)
                  Expanded(child: _Pip(on: i < s.nightProgress, color: _violet, icon: Icons.dark_mode_rounded, small: true)),
              ]),
            ),
            _Card(
              accent: _blue,
              icon: Icons.insights_rounded,
              title: l.thisWeek,
              child: Row(children: [
                _Stat(value: s.week.sessions, label: l.sessionsLabel),
                _Stat(value: s.week.healthyUnplugs, label: l.healthyLabel),
                _Stat(value: s.week.goodNights, label: l.nightsLabel),
              ]),
            ),
            const SizedBox(height: 8),
            Text(l.unlockedEarly, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            if (r.unlocked.isEmpty)
              Text(l.noRewardsYet, style: const TextStyle(color: Colors.white54))
            else
              SizedBox(
                height: 190,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: r.unlockedWorlds.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => _WorldThumb(preset: r.unlockedWorlds.reversed.toList()[i]),
                ),
              ),
            const SizedBox(height: 16),
            ValueListenableBuilder<bool>(
              valueListenable: AppPrefs.alert80,
              builder: (context, on, _) => SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.alert80Toggle),
                value: on,
                onChanged: (v) async {
                  if (v) await Notifications.requestPermission();
                  AppPrefs.alert80.value = v;
                },
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: AppPrefs.weeklySummary,
              builder: (context, on, _) => SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.weeklyToggle),
                value: on,
                onChanged: (v) async {
                  if (v) await Notifications.requestPermission();
                  AppPrefs.weeklySummary.value = v;
                },
              ),
            ),
            if (kDebugMode)
              OutlinedButton(onPressed: Rewards.instance.simulateHealthyStreak, child: Text(l.simulate)),
          ]);
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.accent, required this.icon, required this.title, this.hint, this.trailing, required this.child});

  final Color accent;
  final IconData icon;
  final String title;
  final String? hint;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent.withValues(alpha: 0.16), Colors.white.withValues(alpha: 0.03)],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
        boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.12), blurRadius: 24)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: accent, shadows: [Shadow(color: accent, blurRadius: 12)]),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
          ?trailing,
        ]),
        if (hint != null) ...[
          const SizedBox(height: 6),
          Text(hint!, style: const TextStyle(color: Colors.white60, height: 1.35)),
        ],
        const SizedBox(height: 14),
        child,
      ]),
    );
  }
}

class _Pip extends StatelessWidget {
  const _Pip({required this.on, required this.color, required this.icon, this.small = false});

  final bool on;
  final Color color;
  final IconData icon;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      height: small ? 34 : 52,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: on ? color.withValues(alpha: 0.85) : Colors.white.withValues(alpha: 0.06),
        boxShadow: on ? [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 14)] : null,
      ),
      child: Icon(icon, size: small ? 16 : 24, color: on ? Colors.black : Colors.white24),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(children: [
        Text('$value', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w300)),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12), textAlign: TextAlign.center),
      ]),
    );
  }
}

class _WorldThumb extends StatelessWidget {
  const _WorldThumb({required this.preset});

  final WorldPreset preset;
  static final _charge = ValueNotifier<double>(0.85);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => WorldPage(preset: preset, initialCharge: 0.85))),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 120,
          child: Stack(fit: StackFit.expand, children: [
            WorldView(preset: preset, charge: _charge),
            Align(
              alignment: AlignmentDirectional.bottomStart,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(preset.name,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, shadows: [Shadow(blurRadius: 6)])),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Shown when a healthy-charging reward opens a world.
class RewardCelebration extends StatelessWidget {
  const RewardCelebration({super.key, required this.preset});

  final WorldPreset preset;

  static Future<void> show(BuildContext context, WorldPreset p) => showDialog(
        context: context,
        builder: (_) => RewardCelebration(preset: p),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final accent = preset.palette[3];
    return Dialog(
      backgroundColor: const Color(0xFF0D1014),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28), side: BorderSide(color: accent.withValues(alpha: 0.5))),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.emoji_events_rounded, size: 40, color: const Color(0xFFFFE066), shadows: [Shadow(color: accent, blurRadius: 24)]),
          const SizedBox(height: 8),
          Text(l.newWorldUnlocked, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(l.newWorldBody, style: const TextStyle(color: Colors.white60), textAlign: TextAlign.center),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(height: 240, child: WorldView(preset: preset, charge: _WorldThumb._charge)),
          ),
          const SizedBox(height: 10),
          Text(preset.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: accent)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => WorldPage(preset: preset, initialCharge: 0.85)));
              },
              child: Text(l.openWorld),
            ),
          ),
        ]),
      ),
    );
  }
}
