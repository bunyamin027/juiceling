import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

class ChargeSlider extends StatelessWidget {
  const ChargeSlider({super.key, required this.charge, this.accent = const Color(0xFF39E6A0)});

  final ValueNotifier<double> charge;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = NumberFormat.percentPattern(Localizations.localeOf(context).toLanguageTag());
    return ValueListenableBuilder<double>(
      valueListenable: charge,
      builder: (context, v, _) => Row(children: [
        Icon(Icons.bolt_rounded, color: accent),
        const SizedBox(width: 4),
        Text(l.charge, style: const TextStyle(fontWeight: FontWeight.w600)),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              activeTrackColor: accent,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.15),
              thumbColor: Colors.white,
              overlayColor: accent.withValues(alpha: 0.2),
              trackHeight: 6,
            ),
            child: Slider(value: v, onChanged: (x) => charge.value = x),
          ),
        ),
        SizedBox(
          width: 52,
          child: Text(fmt.format(v),
              textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        ),
      ]),
    );
  }
}

/// Frosted glass panel holding the charge slider.
class ChargeDock extends StatelessWidget {
  const ChargeDock({super.key, required this.charge, this.accent = const Color(0xFF39E6A0)});

  final ValueNotifier<double> charge;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: ChargeSlider(charge: charge, accent: accent),
        ),
      ),
    );
  }
}
