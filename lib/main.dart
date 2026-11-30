import 'dart:async';

import 'core/ads.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter/foundation.dart';

import 'core/automation.dart';
import 'dev/screenshot_studio.dart';
import 'core/charging.dart';
import 'core/live_charge.dart';
import 'core/notifications.dart';
import 'core/pro.dart';
import 'core/remote_flags.dart';
import 'features/paywall/paywall_page.dart';
import 'features/rewards/rewards.dart';
import 'features/rewards/rewards_page.dart';
import 'core/perf.dart';
import 'core/prefs.dart';
import 'core/theme.dart';
import 'core/tilt.dart';
import 'features/charging/charging_page.dart';
import 'features/home/gallery_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/onboarding/setup_wizard.dart';
import 'l10n/app_localizations.dart';
import 'worlds/shader_cache.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Future.wait([ShaderCache.load(), AppPrefs.load()]);
  const shots = String.fromEnvironment('SHOTS');
  if (kDebugMode && shots.isNotEmpty) return runApp(const ScreenshotStudio(out: shots));
  if (kDebugMode && const bool.fromEnvironment('PREVIEW')) return runApp(const PreviewReel());
  Automation.init();
  Tilt.start();
  await Perf.start();
  await Charging.instance.start();
  await Notifications.init();
  await RemoteFlags.init();
  await Pro.instance.init();
  await Rewards.instance.start();
  Ads.init();
  LiveCharge.init();
  runApp(const JuicelingApp());
}

class JuicelingApp extends StatefulWidget {
  const JuicelingApp({super.key});

  @override
  State<JuicelingApp> createState() => _JuicelingAppState();
}

class _JuicelingAppState extends State<JuicelingApp> with WidgetsBindingObserver {
  final _nav = GlobalKey<NavigatorState>();
  final _subs = <StreamSubscription<Object?>>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _subs.add(
      Charging.instance.plugged.listen((on) {
        if (on && WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) _openCharging();
        Charging.log('plugged=$on state=${WidgetsBinding.instance.lifecycleState?.name}');
      }),
    );
    _subs.add(Automation.actions.listen(_run));
    Rewards.instance.newReward.addListener(_celebrate);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final pending = await Automation.takePending();
      if (pending != null) {
        _run(pending);
      } else if (Charging.instance.wantsShow) {
        // Cold start while plugged in (e.g. from an automation): go straight to the show.
        _openCharging();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) async {
    if (s != AppLifecycleState.resumed) return;
    LiveCharge.onResumed();
    final pending = await Automation.takePending();
    if (pending != null) {
      _run(pending);
      return;
    }
    // Charging and the show was not closed during this plug-in: show it.
    await Charging.instance.refresh();
    Charging.log('resumed charging=${Charging.instance.isCharging} wants=${Charging.instance.wantsShow}');
    if (Charging.instance.wantsShow) _openCharging();
    Rewards.instance.refresh();
  }

  void _celebrate() {
    final p = Rewards.instance.newReward.value;
    final ctx = _nav.currentContext;
    if (p == null || ctx == null) return;
    Rewards.instance.newReward.value = null;
    RewardCelebration.show(ctx, p);
  }

  void _run(AutomationAction a) {
    if (SetupTestPage.active.value) {
      SetupTestPage.hit();
      return;
    }
    switch (a) {
      case AutomationAction.showCharging:
        _openCharging();
      case AutomationAction.nextWorld:
        AppPrefs.selectNextWorld();
        _openCharging();
      case AutomationAction.lowPower:
        _openCharging(lowPower: true);
    }
  }

  void _openCharging({bool lowPower = false}) {
    if (!AppPrefs.onboarded.value || SetupTestPage.active.value) return;
    if (!Pro.instance.unlocked && !RemoteFlags.paywallClosable.value) return;
    final nav = _nav.currentState;
    Charging.log('open nav=${nav != null}');
    if (nav != null) ChargingPage.open(nav, lowPower: lowPower);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    Rewards.instance.newReward.removeListener(_celebrate);
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppPrefs.locale,
      builder: (context, code, _) => MaterialApp(
        navigatorKey: _nav,
        locale: code.isEmpty ? null : Locale(code),
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const _Root(),
      ),
    );
  }
}

/// Onboarding first; then the hard paywall unless Pro (or the paywall is closable); then the app.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([Pro.instance, RemoteFlags.paywallClosable, AppPrefs.onboarded]),
      builder: (context, _) {
        if (!AppPrefs.onboarded.value) return const OnboardingPage();
        if (Pro.instance.unlocked || RemoteFlags.paywallClosable.value) return const GalleryPage();
        return const PaywallPage();
      },
    );
  }
}
