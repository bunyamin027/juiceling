import 'dart:ui' as ui;

import '../rewards/rewards.dart';
import '../../core/ads.dart';
import '../../core/analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/prefs.dart';
import '../../core/pro.dart';
import '../../core/remote_flags.dart';
import '../../l10n/app_localizations.dart';
import '../../worlds/presets.dart';
import '../../worlds/world.dart';
import '../../worlds/world_view.dart';
import '../home/gallery_page.dart';
import '../onboarding/setup_wizard.dart';

const _green = Color(0xFF39E6A0);
const _blue = Color(0xFF4FC3FF);
const _violet = Color(0xFFB36BFF);

enum _Kind { yearly, monthly, lifetime }

/// Hard, animated paywall. Prices come from RevenueCat's localized strings.
class PaywallPage extends StatefulWidget {
  const PaywallPage({super.key, this.firstRun = false, this.canClose = false, this.world});

  /// The locked world that opened the paywall; offered for 24 h via a rewarded ad when ads are on.
  final WorldPreset? world;

  /// Part of onboarding: continue to the setup wizard after unlocking.
  final bool firstRun;

  /// Opened from the app (free mode): may be dismissed.
  final bool canClose;

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage> with SingleTickerProviderStateMixin {
  _Kind _selected = _Kind.yearly;
  bool _busy = false;
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  final _bgCharge = ValueNotifier<double>(0.8);

  @override
  void initState() {
    super.initState();
    Pro.instance.addListener(_onPro);
    Analytics.paywallView(widget.firstRun ? 'onboarding' : (widget.canClose ? 'locked_world' : 'launch'));
    if (Pro.instance.configured && Pro.instance.offering == null) Pro.instance.loadOfferings();
  }

  @override
  void dispose() {
    Pro.instance.removeListener(_onPro);
    _pulse.dispose();
    _bgCharge.dispose();
    super.dispose();
  }

  void _onPro() {
    if (!mounted) return;
    if (Pro.instance.unlocked) {
      _leave();
    } else {
      setState(() {});
    }
  }

  bool get _closable => widget.canClose || RemoteFlags.paywallClosable.value;

  void _leave() {
    final nav = Navigator.of(context);
    if (widget.firstRun) {
      nav.pushReplacement(MaterialPageRoute(builder: (_) => const SetupWizard(firstRun: true)));
    } else if (nav.canPop()) {
      nav.pop(true);
    } else {
      nav.pushReplacement(MaterialPageRoute(builder: (_) => const GalleryPage()));
    }
  }

  Package? _package(_Kind k) {
    final o = Pro.instance.offering;
    if (o == null) return null;
    return switch (k) {
      _Kind.yearly => o.annual,
      _Kind.monthly => o.monthly,
      _Kind.lifetime => o.lifetime,
    };
  }

  int? _trialDays(Package? p) {
    final intro = p?.storeProduct.introductoryPrice;
    if (intro == null || intro.price > 0) return null;
    return switch (intro.periodUnit) {
      PeriodUnit.day => intro.periodNumberOfUnits,
      PeriodUnit.week => intro.periodNumberOfUnits * 7,
      PeriodUnit.month => intro.periodNumberOfUnits * 30,
      _ => intro.periodNumberOfUnits,
    };
  }

  Future<void> _buy() async {
    final l = AppLocalizations.of(context);
    final p = _package(_selected);
    if (p == null) return;
    setState(() => _busy = true);
    final r = await Pro.instance.buy(p);
    if (!mounted) return;
    setState(() => _busy = false);
    if (r == PurchaseOutcome.success) {
      final id = p.storeProduct.identifier;
      _selected == _Kind.yearly && _trialDays(p) != null ? Analytics.trialStart(id) : Analytics.purchase(id);
    }
    if (r == PurchaseOutcome.failed || r == PurchaseOutcome.unavailable) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r == PurchaseOutcome.failed ? l.purchaseFailed : l.storeUnavailable)));
    }
  }

  Future<void> _watchAd() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final earned = await Ads.showRewarded();
    if (!mounted) return;
    setState(() => _busy = false);
    if (earned) {
      await Rewards.instance.unlockWithAd(widget.world!);
      if (mounted) Navigator.of(context).maybePop(true);
    } else if (!Ads.ready) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.adNotReady)));
    }
  }

  Future<void> _restore() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final ok = await Pro.instance.restore();
    Analytics.restore(ok == true);
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok == null ? l.storeUnavailable : (ok ? l.restoreDone : l.restoreNone)),
    ));
  }

  Future<void> _redeem() async {
    final l = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.enterCode),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          onSubmitted: (v) => Navigator.of(c).pop(v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(), child: Text(MaterialLocalizations.of(c).cancelButtonLabel)),
          TextButton(onPressed: () => Navigator.of(c).pop(ctrl.text), child: Text(l.redeemCode)),
        ],
      ),
    );
    if (code == null || code.trim().isEmpty || !mounted) return;
    final ok = await Pro.instance.redeemCode(code);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.codeInvalid)));
    }
  }

  String _legal(AppLocalizations l) {
    final p = _package(_selected);
    if (p == null) return '';
    final price = p.storeProduct.priceString;
    return switch (_selected) {
      _Kind.yearly => _trialDays(p) != null ? l.legalTrial(_trialDays(p)!, price) : l.legalYearly(price),
      _Kind.monthly => l.legalMonthly(price),
      _Kind.lifetime => l.legalLifetime(price),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final world = AppPrefs.world;
    final available = _package(_selected) != null;
    final trial = _selected == _Kind.yearly ? _trialDays(_package(_Kind.yearly)) : null;
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        WorldView(preset: world, charge: _bgCharge),
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.3, 0.55, 1],
                colors: [Color(0xCC000000), Color(0x66000000), Color(0xDD000000), Colors.black],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Column(children: [
            SizedBox(
              height: 44,
              child: Row(children: [
                if (_closable)
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white54),
                    onPressed: widget.firstRun
                        ? () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const SetupWizard(firstRun: true)))
                        : () => Navigator.of(context).maybePop(false),
                  ),
                const Spacer(),
                TextButton(onPressed: _busy ? null : _restore, child: Text(l.restorePurchases, style: const TextStyle(color: Colors.white70))),
              ]),
            ),
            const _LockedMarquee(),
            const SizedBox(height: 14),
            ShaderMask(
              shaderCallback: (r) => const LinearGradient(colors: [_green, _blue, _violet]).createShader(r),
              child: Text(l.paywallTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1)),
            ),
            const SizedBox(height: 10),
            for (final f in [l.feat1, l.feat2, l.feat3])
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 3),
                child: Row(children: [
                  const Icon(Icons.bolt_rounded, color: Color(0xFFFFE066), size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(f, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
                ]),
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (final k in [_Kind.monthly, _Kind.yearly, _Kind.lifetime])
                    Expanded(
                      child: _PlanCard(
                        kind: k,
                        package: _package(k),
                        selected: _selected == k,
                        trialDays: k == _Kind.yearly ? _trialDays(_package(k)) : null,
                        onTap: () => setState(() => _selected = k),
                      ),
                    ),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ScaleTransition(
                scale: Tween(begin: 1.0, end: 1.035).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
                child: SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(29),
                      gradient: LinearGradient(colors: available ? const [_green, _blue] : const [Colors.white24, Colors.white24]),
                      boxShadow: available ? [BoxShadow(color: _green.withValues(alpha: 0.5), blurRadius: 24)] : null,
                    ),
                    child: TextButton(
                      onPressed: available && !_busy ? _buy : null,
                      child: _busy
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.black))
                          : Text(trial != null ? l.startTrial : l.continueBtn,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.black)),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.world != null && Ads.enabled)
              TextButton.icon(
                onPressed: _busy ? null : _watchAd,
                icon: const Icon(Icons.play_circle_outline_rounded),
                label: Text(l.watchAdTry),
              ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                available ? _legal(l) : (Pro.instance.configured && Pro.instance.offering == null ? '' : l.storeUnavailable),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: Colors.white54, height: 1.35),
              ),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              TextButton(
                onPressed: () => launchUrl(Uri.parse(AppConfig.privacyUrl)),
                child: Text(l.privacyPolicy, style: const TextStyle(fontSize: 12, color: Colors.white60)),
              ),
              const Text('·', style: TextStyle(color: Colors.white38)),
              TextButton(
                onPressed: () => launchUrl(Uri.parse(AppConfig.eulaUrl)),
                child: Text(l.termsOfUse, style: const TextStyle(fontSize: 12, color: Colors.white60)),
              ),
            ]),
            if (Pro.codesSupported)
              TextButton(
                onPressed: _busy ? null : _redeem,
                child: Text(l.haveCode, style: const TextStyle(fontSize: 12, color: Colors.white54)),
              ),
            if (kDebugMode)
              TextButton(onPressed: Pro.instance.debugUnlock, child: Text(l.debugContinue)),
          ]),
        ),
      ]),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.kind, required this.package, required this.selected, required this.trialDays, required this.onTap});

  final _Kind kind;
  final Package? package;
  final bool selected;
  final int? trialDays;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = switch (kind) {
      _Kind.yearly => l.planYearly,
      _Kind.monthly => l.planMonthly,
      _Kind.lifetime => l.planLifetime,
    };
    final price = package?.storeProduct.priceString ?? '—';
    final sub = switch (kind) {
      _Kind.yearly => trialDays != null
          ? l.freeTrialDays(trialDays!)
          : (package?.storeProduct.pricePerMonthString != null ? l.perMonth(package!.storeProduct.pricePerMonthString!) : ''),
      _Kind.monthly => '',
      _Kind.lifetime => l.oneTimePayment,
    };
    final accent = kind == _Kind.yearly ? _green : (kind == _Kind.monthly ? _blue : _violet);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: EdgeInsets.fromLTRB(5, kind == _Kind.yearly ? 0 : 12, 5, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? accent : Colors.white24, width: selected ? 2 : 1),
          boxShadow: selected ? [BoxShadow(color: accent.withValues(alpha: 0.45), blurRadius: 22)] : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              color: Colors.white.withValues(alpha: selected ? 0.12 : 0.06),
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
              child: Column(children: [
                if (kind == _Kind.yearly)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(10)),
                    child: Text(l.mostPopular,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.black)),
                  ),
                _MiniBattery(full: selected, color: accent),
                const SizedBox(height: 8),
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white70)),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(price, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
                if (sub.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(sub,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(fontSize: 11, color: selected ? accent : Colors.white54, fontWeight: FontWeight.w600)),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Battery glyph that fills up when its plan is selected.
class _MiniBattery extends StatelessWidget {
  const _MiniBattery({required this.full, required this.color});

  final bool full;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(width: 10, height: 4, decoration: BoxDecoration(color: color.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(2))),
      Container(
        width: 26,
        height: 40,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(border: Border.all(color: color, width: 2), borderRadius: BorderRadius.circular(6)),
        alignment: Alignment.bottomCenter,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: full ? 1 : 0.18),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => FractionallySizedBox(
            heightFactor: v,
            widthFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: color,
                boxShadow: [BoxShadow(color: color.withValues(alpha: 0.8), blurRadius: 8)],
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}

/// Six locked worlds sliding by at the top.
class _LockedMarquee extends StatefulWidget {
  const _LockedMarquee();

  @override
  State<_LockedMarquee> createState() => _LockedMarqueeState();
}

class _LockedMarqueeState extends State<_LockedMarquee> with SingleTickerProviderStateMixin {
  static const _w = 78.0, _h = 112.0, _gap = 10.0;
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();
  final _charge = ValueNotifier<double>(0.7);
  late final List<WorldPreset> _worlds = () {
    final seen = <Engine>{};
    final now = DateTime.now();
    final list = <WorldPreset>[];
    for (final w in kWorlds.reversed) {
      if (w.isUnlocked(now) && w.collection != Collection.mono && seen.add(w.engine)) list.add(w);
      if (list.length == 6) break;
    }
    return list;
  }();

  @override
  void dispose() {
    _c.dispose();
    _charge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loop = _worlds.length * (_w + _gap);
    final tiles = [..._worlds, ..._worlds.take(4)];
    return SizedBox(
      height: _h,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, child) => OverflowBox(
            maxWidth: double.infinity,
            alignment: AlignmentDirectional.centerStart,
            child: Transform.translate(offset: Offset(-_c.value * loop, 0), child: child),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (final w in tiles)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: _gap),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: _w,
                    height: _h,
                    child: Stack(fit: StackFit.expand, children: [
                      WorldView(preset: w, charge: _charge),
                      Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                            child: const Icon(Icons.lock_rounded, size: 12, color: Colors.white),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
