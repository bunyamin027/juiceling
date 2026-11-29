import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'painters.dart';

enum Engine { liquid, growth, particles, city, sky, orbit, geometry, voxel, physics, parallax, retro, wave }

/// How the charge level (0..1) drives a world.
enum ChargeRule { level, glow, pace, bloom }

/// Fragment shader (`shaders/<name>.frag`) used by each engine. Also read by the Android wallpaper.
const kEngineShader = {
  Engine.liquid: 'juice',
  Engine.growth: 'butterfly',
  Engine.particles: 'hourglass',
  Engine.city: 'rocket',
  Engine.sky: 'moon',
  Engine.orbit: 'reactor',
  Engine.geometry: 'battery',
  Engine.voxel: 'plasma',
  Engine.physics: 'gauge',
  Engine.parallax: 'lava',
  Engine.retro: 'hearts',
  Engine.wave: 'bolt',
};

enum Collection { calm, cosmos, retro, ocean, forest, neon, sunset, crystal, mech, candy, mono }

class WorldPreset {
  const WorldPreset({
    required this.id,
    required this.name,
    required this.engine,
    required this.palette,
    required this.shapeSet,
    required this.motion,
    required this.chargeRule,
    required this.collection,
    this.unlockDate,
  });

  final String id;

  /// Display name (brand-style, not translated).
  final String name;
  final Engine engine;

  /// [0] background, [1] primary, [2] secondary, [3] accent.
  final List<Color> palette;
  final int shapeSet;
  final int motion;
  final ChargeRule chargeRule;
  final Collection collection;
  final DateTime? unlockDate;

  bool isUnlocked(DateTime now) => unlockDate == null || !now.isBefore(unlockDate!);

  /// Time multiplier; `pace` worlds speed up as the phone charges.
  double speedFor(double charge) =>
      (0.85 + motion * 0.1) * (chargeRule == ChargeRule.pace ? 0.3 + 1.7 * charge : 1.0);
}

/// Per-frame values handed to an engine.
class WorldFrame {
  WorldFrame(this.p, this.t, this.charge, this.tilt, this.quality);

  final WorldPreset p;
  final double t;
  final double charge;
  final Offset tilt;
  final double quality;

  /// Primary quantity (fill height, growth, count...).
  double get amount => switch (p.chargeRule) {
        ChargeRule.level => charge,
        ChargeRule.glow => 0.35 + 0.65 * charge,
        ChargeRule.pace => 0.45 + 0.55 * charge,
        ChargeRule.bloom => math.sqrt(charge),
      };

  /// Brightness 0..1.
  double get glow => switch (p.chargeRule) {
        ChargeRule.glow => 0.2 + 0.8 * charge,
        ChargeRule.bloom => 0.45 + 0.55 * charge,
        _ => 0.8 + 0.2 * charge,
      };

  Color c(int i) => p.palette[i % p.palette.length];
  Color lit(int i) => Color.lerp(shade(c(i), 0.25), c(i), glow)!;
}

/// A world engine bound to one preset.
abstract class World {
  World(this.preset);

  factory World.create(WorldPreset p) =>
      p.engine == Engine.physics ? GaugeWorld(p) : ShaderWorld(p, kEngineShader[p.engine]!);

  final WorldPreset preset;

  /// 1 = full, 0.5 = reduced (low power / slow frames).
  double quality = 1;

  void paint(Canvas canvas, Size size, double t, double charge, Offset tilt) {
    if (size.isEmpty) return;
    draw(canvas, size, WorldFrame(preset, t, charge.clamp(0.0, 1.0), tilt, quality));
  }

  void draw(Canvas canvas, Size size, WorldFrame f);
}

/// Deterministic 0..1 hash.
double hash(int n) {
  var x = (n * 0x27d4eb2d + 0x165667b1) & 0xffffffff;
  x = ((x ^ (x >> 15)) * 0x85ebca6b) & 0xffffffff;
  x = ((x ^ (x >> 13)) * 0xc2b2ae35) & 0xffffffff;
  x = (x ^ (x >> 16)) & 0xffffffff;
  return (x & 0xffffff) / 0xffffff;
}

void fillBg(Canvas c, Size s, Color top, Color bottom) => c.drawRect(
      Offset.zero & s,
      Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, s.height), [top, bottom]),
    );

Color shade(Color c, double k) => Color.lerp(const Color(0xFF000000), c, k.clamp(0.0, 1.0))!;
Color tint(Color c, double k) => Color.lerp(c, const Color(0xFFFFFFFF), k.clamp(0.0, 1.0))!;

Path polygon(Offset c, double r, int n, double rot) {
  final p = Path();
  for (var i = 0; i < n; i++) {
    final a = rot + i * 2 * math.pi / n;
    final o = c + Offset(math.cos(a), math.sin(a)) * r;
    i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
  }
  return p..close();
}
