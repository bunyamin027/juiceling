import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Bolt + big glowing percentage + caption. Shared by the preview and the charging scene.
class ChargeHud extends StatelessWidget {
  const ChargeHud({super.key, required this.level, required this.accent, required this.caption, this.boltVisible = true});

  final ValueListenable<double> level;
  final Color accent;
  final String caption;
  final bool boltVisible;

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (boltVisible)
        Icon(Icons.bolt_rounded, size: 44, color: const Color(0xFFFFE066), shadows: [
          const Shadow(color: Color(0xFFFFC400), blurRadius: 24),
          Shadow(color: accent, blurRadius: 40),
        ]),
      ValueListenableBuilder<double>(
        valueListenable: level,
        builder: (context, v, _) => Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${(v * 100).round()}',
                style: TextStyle(
                  fontSize: 104,
                  height: 1,
                  fontWeight: FontWeight.w300,
                  letterSpacing: -4,
                  color: Color.lerp(Colors.white, accent, 0.15),
                  fontFeatures: const [FontFeature.tabularFigures()],
                  shadows: [
                    Shadow(color: accent, blurRadius: 12),
                    Shadow(color: accent, blurRadius: 36),
                    Shadow(color: accent.withValues(alpha: 0.6), blurRadius: 70),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 14, left: 4),
                child: Text('%',
                    style: TextStyle(
                        fontSize: 34, fontWeight: FontWeight.w400, color: accent, shadows: [Shadow(color: accent, blurRadius: 16)])),
              ),
            ],
          ),
        ),
      ),
      Text(caption, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white70)),
    ]);
  }
}
