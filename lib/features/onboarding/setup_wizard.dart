import 'dart:async';
import '../../core/analytics.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/automation.dart';
import '../../core/notifications.dart';
import '../../core/prefs.dart';
import '../../l10n/app_localizations.dart';
import '../home/gallery_page.dart';

const _green = Color(0xFF39E6A0);

/// After purchase: makes Juiceling open by itself when the charger is connected.
class SetupWizard extends StatefulWidget {
  const SetupWizard({super.key, this.firstRun = false});

  final bool firstRun;

  @override
  State<SetupWizard> createState() => _SetupWizardState();
}

class _SetupWizardState extends State<SetupWizard> {
  void _finish() {
    AppPrefs.onboarded.value = true;
    if (widget.firstRun) {
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const GalleryPage()), (_) => false);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Align(alignment: AlignmentDirectional.centerEnd, child: TextButton(onPressed: _finish, child: Text(l.skip))),
            Text(l.setupTitle, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(Platform.isIOS ? l.setupSubIos : l.setupSubAndroid, style: const TextStyle(color: Colors.white70, height: 1.4)),
            const SizedBox(height: 16),
            Expanded(child: Platform.isIOS ? const _IosSteps() : const _AndroidSteps()),
            const SizedBox(height: 12),
            if (Platform.isIOS)
              OutlinedButton.icon(
                onPressed: () => launchUrl(Uri.parse('shortcuts://')),
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(l.openShortcutsApp),
              ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () async {
                final ok = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const SetupTestPage()));
                if (ok == true && context.mounted) _finish();
              },
              child: Text(l.testIt),
            ),
          ]),
        ),
      ),
    );
  }
}

// ---- iOS: animated mock of the Shortcuts app -------------------------------------------------

class _IosSteps extends StatefulWidget {
  const _IosSteps();

  @override
  State<_IosSteps> createState() => _IosStepsState();
}

class _IosStepsState extends State<_IosSteps> {
  int _i = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 2800), (_) => setState(() => _i = (_i + 1) % 5));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final texts = [l.iosS1, l.iosS2, l.iosS3, l.iosS4, l.iosS5];
    return Column(children: [
      Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _i = (_i + 1) % 5),
          child: AspectRatio(
            aspectRatio: 0.52,
            child: _MockPhone(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: KeyedSubtree(key: ValueKey(_i), child: _mockScreen(context, _i)),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(
          radius: 13,
          backgroundColor: _green,
          child: Text('${_i + 1}', style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.black)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            layoutBuilder: (current, previous) => Stack(
              alignment: AlignmentDirectional.topStart,
              children: [...previous, ?current],
            ),
            child: Text(texts[_i], key: ValueKey(_i), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.35)),
          ),
        ),
      ]),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var k = 0; k < 5; k++)
          Container(
            margin: const EdgeInsets.all(3),
            width: k == _i ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(color: k == _i ? _green : Colors.white24, borderRadius: BorderRadius.circular(3)),
          ),
      ]),
    ]);
  }

  Widget _mockScreen(BuildContext context, int i) {
    final l = AppLocalizations.of(context);
    switch (i) {
      case 0:
        return Center(
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            Opacity(
              opacity: 0.45,
              child: Stack(alignment: Alignment.center, children: [
                const _AppIcon(colors: [Color(0xFF8E8E93), Color(0xFF636366)], icon: Icons.settings_rounded),
                Transform.rotate(angle: 0.7, child: Container(width: 70, height: 4, color: Colors.redAccent)),
              ]),
            ),
            const _Glow(child: _AppIcon(colors: [Color(0xFFFF4F9A), Color(0xFF6B5CFF), Color(0xFF2FD6C6)], icon: Icons.layers_rounded)),
          ]),
        );
      case 1:
        return Column(children: [
          const Spacer(),
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              const Icon(Icons.layers_rounded, color: Colors.black38),
              _Glow(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.check_circle_rounded, color: Color(0xFF0A84FF)),
                  Text(l.mockAutomation, style: const TextStyle(color: Color(0xFF0A84FF), fontSize: 11, fontWeight: FontWeight.w700)),
                ]),
              ),
              const Icon(Icons.grid_view_rounded, color: Colors.black38),
            ]),
          ),
        ]);
      case 2:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Align(alignment: Alignment.topRight, child: _Glow(child: Icon(Icons.add_rounded, color: Color(0xFF0A84FF), size: 30))),
          const SizedBox(height: 8),
          const _Row(icon: Icons.alarm_rounded, text: '··· ···'),
          const _Row(icon: Icons.wifi_rounded, text: '··· ···'),
          _Glow(child: _Row(icon: Icons.battery_charging_full_rounded, text: l.mockCharger, color: const Color(0xFF34C759))),
          const _Row(icon: Icons.nfc_rounded, text: '··· ···'),
        ]);
      case 3:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: 20),
          _Glow(child: _Row(icon: Icons.check_rounded, text: l.mockConnected, color: const Color(0xFF0A84FF))),
          const SizedBox(height: 18),
          _Glow(child: _Row(icon: Icons.check_rounded, text: l.mockRunNow, color: const Color(0xFF0A84FF))),
        ]);
      default:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: 24),
          const _Glow(child: _Row(icon: Icons.bolt_rounded, text: 'Juiceling  ·  Charging World', color: Color(0xFF39E6A0))),
          const Spacer(),
          Align(
            alignment: Alignment.bottomRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(color: const Color(0xFF0A84FF), borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.check_rounded, color: Colors.white),
            ),
          ),
        ]);
    }
  }
}

class _MockPhone extends StatelessWidget {
  const _MockPhone({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: Colors.white24, width: 2),
        boxShadow: const [BoxShadow(color: Color(0x5539E6A0), blurRadius: 40)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Container(color: const Color(0xFFF2F2F7), padding: const EdgeInsets.all(12), child: child),
      ),
    );
  }
}

class _AppIcon extends StatelessWidget {
  const _AppIcon({required this.colors, required this.icon});

  final List<Color> colors;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: LinearGradient(colors: colors)),
      child: Icon(icon, color: Colors.white, size: 34),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.text, this.color = Colors.black38});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        Icon(icon, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}

/// Pulsing highlight around the element to tap.
class _Glow extends StatefulWidget {
  const _Glow({required this.child});

  final Widget child;

  @override
  State<_Glow> createState() => _GlowState();
}

class _GlowState extends State<_Glow> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _green.withValues(alpha: 0.5 + 0.5 * _c.value), width: 3),
          boxShadow: [BoxShadow(color: _green.withValues(alpha: 0.5 * _c.value), blurRadius: 18)],
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}

// ---- Android: permissions --------------------------------------------------------------------

class _AndroidSteps extends StatefulWidget {
  const _AndroidSteps();

  @override
  State<_AndroidSteps> createState() => _AndroidStepsState();
}

class _AndroidStepsState extends State<_AndroidSteps> with WidgetsBindingObserver {
  bool _overlay = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final o = await Automation.canDrawOverlays();
    if (mounted) setState(() => _overlay = o);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListView(children: [
      ValueListenableBuilder<bool>(
        valueListenable: AppPrefs.autoStart,
        builder: (context, on, _) => SwitchListTile(
          title: Text(l.autoOpen),
          subtitle: Text(l.autoOpenHint),
          value: on,
          onChanged: (v) {
            AppPrefs.autoStart.value = v;
            Automation.setAutoStart(v);
          },
        ),
      ),
      ListTile(
        title: Text(l.notificationsLabel),
        trailing: FilledButton.tonal(onPressed: Notifications.requestPermission, child: Text(l.allow)),
      ),
      ListTile(
        title: Text(l.overlayPermission),
        subtitle: Text(l.overlayHint),
        trailing: _overlay ? Chip(label: Text(l.granted)) : FilledButton.tonal(onPressed: Automation.requestOverlay, child: Text(l.allow)),
      ),
    ]);
  }
}

// ---- Setup test --------------------------------------------------------------------------------

/// "Unplug, then plug in": succeeds when the automation (iOS) or service (Android) opens the app.
class SetupTestPage extends StatefulWidget {
  const SetupTestPage({super.key});

  /// While true, automation actions are delivered here instead of opening the charging show.
  static final active = ValueNotifier<bool>(false);
  static final _hits = StreamController<void>.broadcast();

  /// Called by the app when an automation action arrives during the test.
  static void hit() => _hits.add(null);

  @override
  State<SetupTestPage> createState() => _SetupTestPageState();
}

enum _TestState { waiting, success, trouble }

class _SetupTestPageState extends State<SetupTestPage> {
  _TestState _state = _TestState.waiting;
  StreamSubscription<void>? _sub;

  @override
  void initState() {
    super.initState();
    SetupTestPage.active.value = true;
    _sub = SetupTestPage._hits.stream.listen((_) {
      Analytics.setupTestResult(true);
      if (mounted) setState(() => _state = _TestState.success);
    });
  }

  @override
  void dispose() {
    SetupTestPage.active.value = false;
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ios = Platform.isIOS;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: switch (_state) {
            _TestState.waiting => Column(children: [
                const Spacer(),
                const _PlugAnimation(),
                const SizedBox(height: 24),
                Text(l.testTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(ios ? l.testSubIos : l.testSubAndroid,
                    textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, height: 1.4)),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                  const SizedBox(width: 10),
                  Text(l.waiting, style: const TextStyle(color: Colors.white54)),
                ]),
                const Spacer(),
                TextButton(onPressed: () {
                  Analytics.setupTestResult(false);
                  setState(() => _state = _TestState.trouble);
                }, child: Text(l.didntOpen)),
              ]),
            _TestState.success => Column(children: [
                const Spacer(),
                const Icon(Icons.check_circle_rounded, size: 96, color: _green, shadows: [Shadow(color: _green, blurRadius: 30)]),
                const SizedBox(height: 16),
                Text(l.successTitle, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(l.successSub, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l.done)),
                ),
              ]),
            _TestState.trouble => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(l.troubleTitle, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                for (final (i, t) in (ios
                        ? [l.troubleIos1, l.troubleIos2, l.troubleIos3]
                        : [l.troubleAndroid1, l.troubleAndroid2, l.troubleAndroid3])
                    .indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: const Color(0xFFFFB13D),
                        child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.black)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(t, style: const TextStyle(fontSize: 16, height: 1.4))),
                    ]),
                  ),
                const Spacer(),
                if (ios)
                  OutlinedButton.icon(
                    onPressed: () => launchUrl(Uri.parse('shortcuts://')),
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: Text(l.openShortcutsApp),
                  ),
                const SizedBox(height: 8),
                FilledButton(onPressed: () => setState(() => _state = _TestState.waiting), child: Text(l.tryAgain)),
                TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.skip)),
              ]),
          },
        ),
      ),
    );
  }
}

class _PlugAnimation extends StatefulWidget {
  const _PlugAnimation();

  @override
  State<_PlugAnimation> createState() => _PlugAnimationState();
}

class _PlugAnimationState extends State<_PlugAnimation> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final v = _c.value;
        final gap = v < 0.5 ? 40 * (v / 0.5) : 40 * (1 - (v - 0.5) / 0.5);
        return Column(children: [
          const Icon(Icons.smartphone_rounded, size: 90, color: Colors.white70),
          SizedBox(height: 6 + gap),
          Icon(Icons.power_rounded, size: 48, color: Color.lerp(Colors.white38, _green, 1 - gap / 40)),
        ]);
      },
    );
  }
}
