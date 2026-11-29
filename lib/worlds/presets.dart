import 'package:flutter/painting.dart';

import 'world.dart';

/// Launch-relative schedule for the 20 dated worlds (2–3 per week).
final DateTime kLaunchDate = DateTime(2027, 1, 4);

/// liquid & particles have 10 presets, the others 9 → 110.
int _countFor(Engine e) => (e == Engine.liquid || e == Engine.particles) ? 10 : 9;

List<Color> _palette(Collection c, int g) {
  final (hue, sat, light, accent) = switch (c) {
    Collection.calm => (195.0, 0.9, 0.55, 50.0),
    Collection.cosmos => (265.0, 0.9, 0.62, 60.0),
    Collection.retro => (320.0, 1.0, 0.6, 170.0),
    Collection.ocean => (192.0, 0.95, 0.55, 60.0),
    Collection.forest => (140.0, 0.8, 0.52, 70.0),
    Collection.neon => (295.0, 1.0, 0.6, 160.0),
    Collection.sunset => (15.0, 0.95, 0.58, 40.0),
    Collection.crystal => (175.0, 0.9, 0.56, 50.0),
    Collection.mech => (32.0, 0.9, 0.55, 30.0),
    Collection.candy => (330.0, 0.95, 0.64, 60.0),
    Collection.mono => (215.0, 0.35, 0.7, 0.0),
  };
  final h = (hue + (g * 47) % 50 - 25) % 360;
  Color x(double dh, double s, double l) =>
      HSLColor.fromAHSL(1, (h + dh) % 360, s.clamp(0.0, 1.0), l.clamp(0.0, 1.0)).toColor();
  return [
    x(0, sat * 0.85, 0.07 + (g % 3) * 0.012),
    x(0, sat, light),
    x(35.0 + (g % 5) * 12, sat, light * 0.95),
    x(accent - (g % 4) * 15, sat + 0.05, light + 0.08),
  ];
}

const _nouns = {
  Engine.liquid: 'Juice', Engine.growth: 'Wings', Engine.particles: 'Sands', Engine.city: 'Rocket',
  Engine.sky: 'Moon', Engine.orbit: 'Reactor', Engine.geometry: 'Cell', Engine.voxel: 'Plasma',
  Engine.physics: 'Gauge', Engine.parallax: 'Lava', Engine.retro: 'Hearts', Engine.wave: 'Bolt',
};

const _adjectives = {
  Collection.calm: ['Still', 'Hush', 'Mist', 'Dew', 'Lull', 'Haze', 'Drowse', 'Breeze', 'Slumber', 'Tide', 'Quiet', 'Ease'],
  Collection.cosmos: ['Nova', 'Quasar', 'Pulsar', 'Zenith', 'Comet', 'Vega', 'Nebula', 'Lyra', 'Orion', 'Astra', 'Cygnus', 'Sirius'],
  Collection.retro: ['Arcade', 'Cassette', 'Vapor', 'Chrome', 'Laser', 'Disco', 'Pixel', 'Turbo', 'Synth', 'Vinyl', 'Rewind', 'Cosmo'],
  Collection.ocean: ['Lagoon', 'Coral', 'Abyss', 'Reef', 'Kelp', 'Tidal', 'Marina', 'Pearl', 'Current', 'Atoll', 'Surf', 'Deep'],
  Collection.forest: ['Moss', 'Fern', 'Cedar', 'Willow', 'Grove', 'Pine', 'Ivy', 'Thicket', 'Sage', 'Birch', 'Hollow', 'Glade'],
  Collection.neon: ['Volt', 'Flux', 'Plasma', 'Glitch', 'Hyper', 'Ion', 'Strobe', 'Prism', 'Fuse', 'Zap', 'Glow', 'Rave'],
  Collection.sunset: ['Ember', 'Amber', 'Dusk', 'Blaze', 'Saffron', 'Coral', 'Golden', 'Mirage', 'Solar', 'Copper', 'Flare', 'Sienna'],
  Collection.crystal: ['Quartz', 'Opal', 'Topaz', 'Glacier', 'Frost', 'Beryl', 'Jade', 'Halo', 'Aqua', 'Ice', 'Facet', 'Gleam'],
  Collection.mech: ['Gear', 'Brass', 'Piston', 'Rivet', 'Cog', 'Forge', 'Dynamo', 'Steel', 'Torque', 'Valve', 'Anvil', 'Spark'],
  Collection.candy: ['Sorbet', 'Bubble', 'Taffy', 'Sugar', 'Gummy', 'Berry', 'Mochi', 'Peach', 'Cherry', 'Fizz', 'Jelly', 'Melon'],
  Collection.mono: ['Ink', 'Ash', 'Graphite', 'Slate', 'Silver', 'Shadow', 'Chalk', 'Onyx', 'Pewter', 'Smoke', 'Carbon', 'Pale'],
};

List<DateTime> _schedule(int n) {
  final out = <DateTime>[];
  for (var week = 0; out.length < n; week++) {
    final days = week.isEven ? const [0, 2, 4] : const [0, 3];
    for (final d in days) {
      if (out.length < n) out.add(kLaunchDate.add(Duration(days: week * 7 + d)));
    }
  }
  return out;
}

List<WorldPreset> _build() {
  final raw = <WorldPreset>[];
  final datedIds = <String>[];
  var g = 0;
  final perCollection = <Collection, int>{};
  for (final e in Engine.values) {
    final count = _countFor(e);
    for (var i = 0; i < count; i++) {
      final col = Collection.values[(e.index * 3 + i) % Collection.values.length];
      final id = '${e.name}_${i + 1}';
      final ci = perCollection.update(col, (v) => v + 1, ifAbsent: () => 0);
      var adj = _adjectives[col]![ci % 12];
      if (adj == _nouns[e]) adj = _adjectives[col]![(ci + 6) % 12];
      raw.add(WorldPreset(
        id: id,
        name: '$adj ${_nouns[e]}',
        engine: e,
        palette: _palette(col, g),
        shapeSet: i,
        motion: (i * 3) % 10,
        chargeRule: ChargeRule.values[(i + e.index) % ChargeRule.values.length],
        collection: col,
      ));
      g++;
    }
  }
  // 20 dated worlds: last preset of each engine (12) + second-to-last of the first 8.
  for (final e in Engine.values) {
    datedIds.add('${e.name}_${_countFor(e)}');
  }
  for (final e in Engine.values.take(8)) {
    datedIds.add('${e.name}_${_countFor(e) - 1}');
  }
  final dates = _schedule(datedIds.length);
  return [
    for (final p in raw)
      datedIds.contains(p.id)
          ? WorldPreset(
              id: p.id,
              name: p.name,
              engine: p.engine,
              palette: p.palette,
              shapeSet: p.shapeSet,
              motion: p.motion,
              chargeRule: p.chargeRule,
              collection: p.collection,
              unlockDate: dates[datedIds.indexOf(p.id)],
            )
          : p,
  ];
}

final List<WorldPreset> kWorlds = _build();

WorldPreset worldById(String id) => kWorlds.firstWhere((w) => w.id == id, orElse: () => kWorlds.first);

/// Worlds usable without Pro when the paywall is closable (free mode).
final List<WorldPreset> kFreeWorlds = [
  for (final e in const [Engine.geometry, Engine.liquid, Engine.sky])
    kWorlds.firstWhere((w) => w.engine == e && w.unlockDate == null && w.collection != Collection.mono),
];
