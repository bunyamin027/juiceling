import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../worlds/world.dart';
import '../../worlds/world_view.dart';
import '../../core/charging.dart';
import '../../core/prefs.dart';
import '../../core/wallpaper.dart';
import '../charging/charging_page.dart';
import '../rewards/rewards.dart';
import 'charge_hud.dart';
import 'charge_slider.dart';
import 'collection_names.dart';

/// Full-screen world with a large charge readout, slider and touch tilt.
class WorldPage extends StatefulWidget {
  const WorldPage({super.key, required this.preset, required this.initialCharge});

  final WorldPreset preset;
  final double initialCharge;

  @override
  State<WorldPage> createState() => _WorldPageState();
}

class _WorldPageState extends State<WorldPage> {
  late final _charge = ValueNotifier<double>(widget.initialCharge);

  @override
  void dispose() {
    _charge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final accent = widget.preset.palette[3];
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        WorldView(preset: widget.preset, charge: _charge, touchTilt: true, dimAfter: const Duration(minutes: 3)),
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.28, 0.75, 1],
                colors: [Color(0x99000000), Colors.transparent, Colors.transparent, Color(0x99000000)],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Column(children: [
            Row(children: [
              const BackButton(),
              const Spacer(),
              Text(collectionName(l, widget.preset.collection).toUpperCase(),
                  style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w800, fontSize: 12, color: accent)),
              const SizedBox(width: 12),
              ValueListenableBuilder<String>(
                valueListenable: AppPrefs.selectedWorld,
                builder: (context, id, _) {
                  final inUse = id == widget.preset.id;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: FilledButton.tonalIcon(
                      onPressed: inUse || !Rewards.instance.isOpen(widget.preset)
                          ? null
                          : () {
                              AppPrefs.selectedWorld.value = widget.preset.id;
                              if (Charging.instance.isCharging) ChargingPage.open(Navigator.of(context));
                            },
                      icon: Icon(inUse ? Icons.check_rounded : Icons.bolt_rounded, size: 18),
                      label: Text(inUse ? l.inUse : l.useForCharging),
                    ),
                  );
                },
              ),
            ]),
            ChargeHud(level: _charge, accent: accent, caption: widget.preset.name),
            const Spacer(),
            if (LiveWallpaper.supported)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FilledButton.tonalIcon(
                  onPressed: () => LiveWallpaper.set(widget.preset),
                  icon: const Icon(Icons.wallpaper_rounded),
                  label: Text(l.setLiveWallpaper),
                ),
              ),
            Text(l.tiltHint, style: const TextStyle(color: Colors.white54, fontSize: 13)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: ChargeDock(charge: _charge, accent: accent),
            ),
          ]),
        ),
      ]),
    );
  }
}
