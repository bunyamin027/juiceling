import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:intl/intl.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/charging.dart';
import '../../core/perf.dart';
import '../../core/prefs.dart';
import '../../l10n/app_localizations.dart';
import '../../worlds/presets.dart';
import '../../worlds/world_view.dart';
import '../home/charge_hud.dart';

/// Full-screen charging show: selected world, live level, clock and time to full.
class ChargingPage extends StatefulWidget {
  const ChargingPage({super.key, this.lowPower = false});

  final bool lowPower;

  static bool _isOpen = false;

  /// Pushes the show unless it is already on screen.
  static void open(NavigatorState nav, {bool lowPower = false}) {
    if (_isOpen) return;
    _isOpen = true;
    nav
        .push(PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, a, _) => FadeTransition(opacity: a, child: ChargingPage(lowPower: lowPower)),
        ))
        .whenComplete(() {
      _isOpen = false;
      Charging.instance.dismissedFor = Charging.instance.pluggedAt;
    });
  }

  @override
  State<ChargingPage> createState() => _ChargingPageState();
}

class _ChargingPageState extends State<ChargingPage> with WidgetsBindingObserver {
  final _level = ValueNotifier<double>(Charging.instance.level / 100);
  Timer? _clock;
  Timer? _hideControls;
  Timer? _review;
  bool _controls = false;

  @override
  void initState() {
    super.initState();
    Charging.instance.addListener(_onCharge);
    AppPrefs.selectedWorld.addListener(_rebuild);
    WidgetsBinding.instance.addObserver(this);
    // Re-assert "keep screen on" regularly: it can be lost when the app was started in the background
    // (Shortcuts automation) or returned from the lock screen.
    _clock = Timer.periodic(const Duration(seconds: 15), (_) {
      _keepAwake();
      _rebuild();
    });
    _keepAwake();
    _review = Timer(const Duration(seconds: 20), _askReview);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    if (widget.lowPower) Perf.forceLow = true;
  }

  /// Asks for an App Store / Play rating once, after the first charging show that ran for a while.
  Future<void> _askReview() async {
    if (AppPrefs.reviewAsked || !Charging.instance.isCharging) return;
    await AppPrefs.markReviewAsked();
    final r = InAppReview.instance;
    if (await r.isAvailable()) r.requestReview();
  }

  void _keepAwake() {
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) WakelockPlus.enable();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) {
      _keepAwake();
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _onCharge() {
    _level.value = Charging.instance.level / 100;
    _rebuild();
  }

  void _toggleControls() {
    setState(() => _controls = !_controls);
    _hideControls?.cancel();
    if (_controls) _hideControls = Timer(const Duration(seconds: 4), () => mounted ? setState(() => _controls = false) : null);
  }

  @override
  void dispose() {
    Charging.instance.removeListener(_onCharge);
    AppPrefs.selectedWorld.removeListener(_rebuild);
    _clock?.cancel();
    _hideControls?.cancel();
    _review?.cancel();
    _level.dispose();
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    Perf.forceLow = false;
    super.dispose();
  }

  String _status(AppLocalizations l) {
    final c = Charging.instance;
    if (c.isFull) return l.fullyCharged;
    if (!c.isCharging) return l.notCharging;
    final eta = c.timeToFull;
    if (eta == null) return l.charging;
    final h = eta.inHours, m = eta.inMinutes % 60;
    return l.fullIn(h > 0 ? l.durHm(h, m) : l.durM(m));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final preset = worldById(AppPrefs.selectedWorld.value);
    final accent = preset.palette[3];
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dim = Duration(minutes: widget.lowPower ? 1 : AppPrefs.dimMinutes.value);
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggleControls,
        child: Stack(fit: StackFit.expand, children: [
          WorldView(key: ValueKey(preset.id), preset: preset, charge: _level, dimAfter: dim),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, 0.3, 0.8, 1],
                  colors: [Color(0xAA000000), Colors.transparent, Colors.transparent, Color(0x88000000)],
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: SafeArea(
              child: Column(children: [
                const SizedBox(height: 8),
                Text(DateFormat.Hm(locale).format(DateTime.now()),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.white70, letterSpacing: 1)),
                const SizedBox(height: 4),
                ChargeHud(level: _level, accent: accent, caption: _status(l)),
              ]),
            ),
          ),
          SafeArea(
            child: AnimatedOpacity(
              opacity: _controls ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              child: IgnorePointer(
                ignoring: !_controls,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      _Pill(icon: Icons.close_rounded, label: '', onTap: () => Navigator.of(context).maybePop()),
                      const SizedBox(width: 12),
                      _Pill(icon: Icons.skip_next_rounded, label: l.nextWorld, onTap: AppPrefs.selectNextWorld),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.12),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon),
            if (label.isNotEmpty) ...[const SizedBox(width: 8), Text(label, style: const TextStyle(fontWeight: FontWeight.w600))],
          ]),
        ),
      ),
    );
  }
}
