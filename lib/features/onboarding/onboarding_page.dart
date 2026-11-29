import 'dart:async';

import '../../core/analytics.dart';
import 'package:flutter/material.dart';

import '../../core/charging.dart';
import '../../core/notifications.dart';
import '../../core/prefs.dart';
import '../../l10n/app_localizations.dart';
import '../../worlds/presets.dart';
import '../../worlds/world.dart';
import '../../worlds/world_view.dart';
import '../home/collection_names.dart';
import '../paywall/paywall_page.dart';

WorldPreset _pick(Engine e, [Collection? prefer]) {
  final now = DateTime.now();
  final open = kWorlds.where((w) => w.engine == e && w.isUnlocked(now)).toList();
  return open.firstWhere((w) => w.collection == prefer, orElse: () => open.first);
}

/// A distinctive scene for each style card (the chosen one becomes the charging world).
WorldPreset _style(Collection c) => switch (c) {
      Collection.calm => _pick(Engine.sky, Collection.calm),
      Collection.cosmos => _pick(Engine.orbit, Collection.cosmos),
      Collection.retro => _pick(Engine.retro, Collection.retro),
      _ => _pick(Engine.geometry, c),
    };

/// First-run flow: five short, live steps, then the paywall (target: under 60 seconds).
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> with SingleTickerProviderStateMixin {
  static const _steps = 5;
  final _pc = PageController();
  int _step = 0;

  // Step 1: the glass fills when the charger is connected (or by dragging).
  final _fill = ValueNotifier<double>(0.12);
  late final AnimationController _rise;
  double _riseFrom = 0.12, _riseTo = 0.12;
  StreamSubscription<bool>? _plugSub;

  final _half = ValueNotifier<double>(0.75);
  late final _water = _pick(Engine.liquid, Collection.ocean);
  late final _plasma = _pick(Engine.voxel, Collection.neon);
  late final _moon = _pick(Engine.sky, Collection.cosmos);
  late final _battery = _pick(Engine.geometry, Collection.crystal);
  late final _styles = [Collection.calm, Collection.cosmos, Collection.retro];
  late Collection _chosen = Collection.cosmos;

  @override
  void initState() {
    super.initState();
    _rise = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
      ..addListener(() => _fill.value = _riseFrom + (_riseTo - _riseFrom) * Curves.easeOutCubic.transform(_rise.value));
    _plugSub = Charging.instance.plugged.listen((on) {
      if (on) _riseToLevel();
    });
    if (Charging.instance.isCharging) WidgetsBinding.instance.addPostFrameCallback((_) => _riseToLevel());
  }

  void _riseToLevel() {
    _riseFrom = _fill.value;
    _riseTo = (Charging.instance.level / 100).clamp(0.5, 1.0);
    _rise.forward(from: 0);
    setState(() {});
  }

  @override
  void dispose() {
    _plugSub?.cancel();
    _rise.dispose();
    _fill.dispose();
    _half.dispose();
    _pc.dispose();
    super.dispose();
  }

  void _next() {
    Analytics.onboardingStep(_step + 1);
    if (_step == 2) AppPrefs.selectedWorld.value = _style(_chosen).id;
    if (_step < _steps - 1) {
      setState(() => _step++);
      _pc.animateToPage(_step, duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
    } else {
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, a, _) => FadeTransition(opacity: a, child: const PaywallPage(firstRun: true)),
      ));
    }
  }

  Future<void> _allowNotifications() async {
    final ok = await Notifications.requestPermission();
    if (ok) AppPrefs.alert80.value = true;
    _next();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final plugged = Charging.instance.isCharging;
    return Scaffold(
      body: PageView(
        controller: _pc,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _Step(
            world: _water,
            charge: _fill,
            title: l.ob1Title,
            subtitle: l.ob1Sub,
            step: 0,
            extra: plugged
                ? null
                : Column(children: [
                    Text(l.ob1Drag, style: const TextStyle(color: Colors.white60)),
                    ValueListenableBuilder<double>(
                      valueListenable: _fill,
                      builder: (context, v, _) => Slider(value: v, onChanged: (x) => _fill.value = x),
                    ),
                  ]),
            action: FilledButton(onPressed: _next, child: Text(l.continueBtn)),
          ),
          _Step(
            world: _plasma,
            charge: _half,
            touchTilt: true,
            title: l.ob2Title,
            subtitle: l.ob2Sub,
            step: 1,
            action: FilledButton(onPressed: _next, child: Text(l.continueBtn)),
          ),
          _StyleStep(
            styles: _styles,
            chosen: _chosen,
            onChoose: (c) => setState(() => _chosen = c),
            title: l.ob3Title,
            subtitle: l.ob3Sub,
            action: FilledButton(onPressed: _next, child: Text(l.continueBtn)),
          ),
          _Step(
            world: _moon,
            charge: _half,
            title: l.ob4Title,
            subtitle: l.ob4Sub,
            step: 3,
            action: Row(children: [
              Expanded(child: OutlinedButton(onPressed: _next, child: Text(l.no))),
              const SizedBox(width: 12),
              Expanded(child: FilledButton(onPressed: _next, child: Text(l.yes))),
            ]),
          ),
          _Step(
            world: _battery,
            charge: _half,
            title: l.ob5Title,
            subtitle: l.ob5Sub,
            step: 4,
            action: Column(children: [
              SizedBox(width: double.infinity, child: FilledButton(onPressed: _allowNotifications, child: Text(l.allowNotifications))),
              TextButton(onPressed: _next, child: Text(l.notNow)),
            ]),
          ),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      for (var i = 0; i < 5; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: i == step ? 22 : 7,
          height: 7,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: i == step ? const Color(0xFF39E6A0) : Colors.white24,
          ),
        ),
    ]);
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.world,
    required this.charge,
    required this.title,
    required this.subtitle,
    required this.step,
    required this.action,
    this.extra,
    this.touchTilt = false,
  });

  final WorldPreset world;
  final ValueNotifier<double> charge;
  final String title;
  final String subtitle;
  final int step;
  final Widget action;
  final Widget? extra;
  final bool touchTilt;

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      // The world fills the upper part so the text below stays readable.
      Align(
        alignment: Alignment.topCenter,
        child: FractionallySizedBox(
          heightFactor: 0.74,
          child: WorldView(preset: world, charge: charge, touchTilt: touchTilt),
        ),
      ),
      const IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 0.55, 0.74, 1],
              colors: [Colors.transparent, Colors.transparent, Colors.black, Colors.black],
            ),
          ),
        ),
      ),
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Column(children: [
            _Dots(step: step),
            const Spacer(),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, height: 1.15, letterSpacing: -0.3)),
            const SizedBox(height: 10),
            Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.white70, height: 1.4)),
            if (extra != null) ...[const SizedBox(height: 12), extra!],
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: action),
          ]),
        ),
      ),
    ]);
  }
}

class _StyleStep extends StatelessWidget {
  const _StyleStep({
    required this.styles,
    required this.chosen,
    required this.onChoose,
    required this.title,
    required this.subtitle,
    required this.action,
  });

  final List<Collection> styles;
  final Collection chosen;
  final ValueChanged<Collection> onChoose;
  final String title;
  final String subtitle;
  final Widget action;
  static final _charge = ValueNotifier<double>(0.8);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(children: [
          const _Dots(step: 2),
          const SizedBox(height: 20),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60)),
          const SizedBox(height: 18),
          Expanded(
            child: Row(children: [
              for (final c in styles)
                Expanded(
                  child: GestureDetector(
                    onTap: () => onChoose(c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        color: c == chosen ? _style(c).palette[3] : Colors.white12,
                        boxShadow: c == chosen ? [BoxShadow(color: _style(c).palette[3].withValues(alpha: 0.6), blurRadius: 24)] : null,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(fit: StackFit.expand, children: [
                          WorldView(preset: _style(c), charge: _charge),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              color: Colors.black54,
                              child: Text(collectionName(l, c),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w800)),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: action),
        ]),
      ),
    );
  }
}
