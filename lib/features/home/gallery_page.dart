import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/charging.dart';
import '../../l10n/app_localizations.dart';
import '../../core/pro.dart';
import '../charging/charging_page.dart';
import '../paywall/paywall_page.dart';
import '../rewards/rewards.dart';
import '../rewards/rewards_page.dart';
import '../settings/settings_page.dart';
import '../../worlds/presets.dart';
import '../../worlds/world.dart';
import '../../worlds/world_view.dart';
import 'charge_slider.dart';
import 'collection_names.dart';
import 'world_page.dart';

const _brand = [Color(0xFF39E6A0), Color(0xFF4FC3FF), Color(0xFFB36BFF)];

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  /// Preview slider; starts at the real battery level.
  final _charge = ValueNotifier<double>((Charging.instance.level / 100).clamp(0.05, 1.0));
  final _pc = PageController(viewportFraction: 0.74);
  Collection? _filter;

  late final List<WorldPreset> _sorted = [...kWorlds]
    ..sort((a, b) {
      final c = a.collection.index.compareTo(b.collection.index);
      return c != 0 ? c : a.id.compareTo(b.id);
    });

  /// One hero world per engine, battery first, avoiding the grey collection.
  late final List<WorldPreset> _featured = [
    for (final e in [Engine.geometry, ...Engine.values.where((e) => e != Engine.geometry)])
      kWorlds.firstWhere((w) => w.engine == e && w.unlockDate == null && w.collection != Collection.mono),
  ];

  late final List<WorldPreset> _collectionSamples = [
    for (final c in Collection.values) kWorlds.firstWhere((w) => w.collection == c),
  ];

  void _onRewards() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    Rewards.instance.addListener(_onRewards);
    Pro.instance.addListener(_onRewards);
  }

  @override
  void dispose() {
    Rewards.instance.removeListener(_onRewards);
    Pro.instance.removeListener(_onRewards);
    _charge.dispose();
    _pc.dispose();
    super.dispose();
  }

  void _open(WorldPreset p) {
    if (Rewards.instance.needsPro(p)) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => PaywallPage(canClose: true, world: p)));
      return;
    }
    _openWorld(p);
  }

  void _openWorld(WorldPreset p) => Navigator.of(context).push(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, a, _) => FadeTransition(
          opacity: a,
          child: WorldPage(preset: p, initialCharge: _charge.value),
        ),
      ));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);
    final list = _filter == null ? _sorted : _sorted.where((w) => w.collection == _filter).toList();
    return Scaffold(
      body: Stack(children: [
        CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(22, 10, 22, 4),
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      ShaderMask(
                        shaderCallback: (r) => const LinearGradient(colors: _brand).createShader(r),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(l.appTitle,
                              maxLines: 1,
                              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1)),
                        ),
                      ),
                      Text(l.worldsCount(kWorlds.length), style: const TextStyle(color: Colors.white60)),
                    ]),
                  ),
                  _ChargeBadge(onTap: () => ChargingPage.open(Navigator.of(context))),
                  IconButton(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RewardsPage())),
                    icon: const Icon(Icons.emoji_events_rounded),
                  ),
                  IconButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsPage())), icon: const Icon(Icons.settings_rounded)),
                ]),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: size.height * 0.5,
              child: PageView.builder(
                controller: _pc,
                itemCount: _featured.length,
                itemBuilder: (context, i) => AnimatedBuilder(
                  animation: _pc,
                  builder: (context, child) {
                    final page = _pc.hasClients && _pc.position.haveDimensions ? _pc.page ?? 0 : 0.0;
                    final dist = (page - i).abs().clamp(0.0, 1.0);
                    return Transform.scale(scale: 1 - dist * 0.12, child: Opacity(opacity: 1 - dist * 0.45, child: child));
                  },
                  child: _FeaturedCard(preset: _featured[i], charge: _charge, onTap: () => _open(_featured[i])),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  _Chip(label: l.all, colors: _brand, selected: _filter == null, onTap: () => setState(() => _filter = null)),
                  for (final f in _collectionSamples)
                    _Chip(
                      label: collectionName(l, f.collection),
                      colors: [f.palette[1], f.palette[3]],
                      selected: _filter == f.collection,
                      onTap: () => setState(() => _filter = f.collection),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _Tile(preset: list[i], charge: _charge, onTap: () => _open(list[i])),
                childCount: list.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.62,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
              ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 110 + MediaQuery.paddingOf(context).bottom)),
        ]),
        PositionedDirectional(
          start: 16,
          end: 16,
          bottom: 12 + MediaQuery.paddingOf(context).bottom,
          child: ChargeDock(charge: _charge),
        ),
      ]),
    );
  }
}

/// Real battery level; tap to start the charging show.
class _ChargeBadge extends StatelessWidget {
  const _ChargeBadge({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.percentPattern(Localizations.localeOf(context).toLanguageTag());
    return ListenableBuilder(
      listenable: Charging.instance,
      builder: (context, _) {
        final c = Charging.instance;
        return GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(colors: [_brand[0].withValues(alpha: 0.25), _brand[1].withValues(alpha: 0.15)]),
              border: Border.all(color: _brand[0].withValues(alpha: 0.5)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(c.isCharging ? Icons.bolt_rounded : Icons.battery_std_rounded, size: 18, color: const Color(0xFF39E6A0)),
              Text(fmt.format(c.level / 100), style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(width: 4),
              const Icon(Icons.play_arrow_rounded, size: 18),
            ]),
          ),
        );
      },
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.preset, required this.charge, required this.onTap});

  final WorldPreset preset;
  final ValueNotifier<double> charge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = kWorlds.where((w) => w.collection == preset.collection).length;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(34),
          boxShadow: [
            BoxShadow(color: preset.palette[1].withValues(alpha: 0.55), blurRadius: 40, spreadRadius: -8, offset: const Offset(0, 18)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: Stack(fit: StackFit.expand, children: [
            WorldView(preset: preset, charge: charge),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.55, 1],
                  colors: [Colors.transparent, Color(0xCC000000)],
                ),
              ),
            ),
            PositionedDirectional(
              start: 22,
              end: 22,
              bottom: 20,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(collectionName(l, preset.collection).toUpperCase(),
                    style: TextStyle(fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.w800, color: preset.palette[3])),
                Text(preset.name,
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                    overflow: TextOverflow.ellipsis),
                Text(l.worldsCount(n), style: const TextStyle(color: Colors.white60)),
              ]),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(34),
                border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.colors, required this.selected, required this.onTap});

  final String label;
  final List<Color> colors;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: selected ? LinearGradient(colors: colors) : null,
            color: selected ? null : Colors.white.withValues(alpha: 0.07),
            border: Border.all(color: selected ? Colors.transparent : Colors.white.withValues(alpha: 0.12)),
            boxShadow: selected ? [BoxShadow(color: colors.first.withValues(alpha: 0.5), blurRadius: 16)] : null,
          ),
          child: Text(label,
              style: TextStyle(fontWeight: FontWeight.w700, color: selected ? Colors.black : Colors.white70)),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.preset, required this.charge, required this.onTap});

  final WorldPreset preset;
  final ValueNotifier<double> charge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locked = !Rewards.instance.isOpen(preset);
    final pro = Rewards.instance.needsPro(preset);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(1.4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [preset.palette[1].withValues(alpha: 0.9), preset.palette[3].withValues(alpha: 0.4)],
          ),
          boxShadow: [BoxShadow(color: preset.palette[1].withValues(alpha: 0.28), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22.6),
          child: Stack(fit: StackFit.expand, children: [
            WorldView(preset: preset, charge: charge),
            if (locked) const ColoredBox(color: Color(0x99000000)),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.6, 1],
                  colors: [Colors.transparent, Color(0xAA000000)],
                ),
              ),
            ),
            PositionedDirectional(
              start: 12,
              end: 12,
              bottom: 10,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (pro)
                  Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: const LinearGradient(colors: [Color(0xFFFFE066), Color(0xFFFFB13D)]),
                    ),
                    child: Text(l.proBadge, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.black)),
                  )
                else if (locked)
                  Row(children: [
                    const Icon(Icons.lock_rounded, size: 14, color: Colors.white70),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(l.unlocksOn(DateFormat.MMMd(locale).format(preset.unlockDate!)),
                          style: const TextStyle(fontSize: 11, color: Colors.white70), overflow: TextOverflow.ellipsis),
                    ),
                  ]),
                Text(preset.name,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: -0.2),
                    overflow: TextOverflow.ellipsis),
                Text(collectionName(l, preset.collection).toUpperCase(),
                    style: TextStyle(
                        fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w700, color: preset.palette[3]),
                    overflow: TextOverflow.ellipsis),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
