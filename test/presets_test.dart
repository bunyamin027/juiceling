import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:juiceling/worlds/presets.dart';
import 'package:juiceling/worlds/world.dart';

void main() {
  test('110 worlds, 90 open and 20 dated', () {
    expect(kWorlds.length, 110);
    expect(kWorlds.map((w) => w.id).toSet().length, 110);
    expect(kWorlds.where((w) => w.unlockDate != null).length, 20);
    expect(kWorlds.map((w) => w.collection).toSet().length, inInclusiveRange(10, 12));
    expect(Engine.values.length, 12);
    expect(kWorlds.map((w) => w.name).toSet().length, 110);
  });

  test('presets in the same engine differ in at least 3 of 4 traits', () {
    for (final e in Engine.values) {
      final list = kWorlds.where((w) => w.engine == e).toList();
      for (var i = 0; i < list.length; i++) {
        for (var j = i + 1; j < list.length; j++) {
          final a = list[i], b = list[j];
          final diff = [
            a.shapeSet != b.shapeSet,
            a.motion != b.motion,
            a.chargeRule != b.chargeRule,
            !_samePalette(a.palette, b.palette),
          ].where((d) => d).length;
          expect(diff, greaterThanOrEqualTo(3), reason: '${a.id} vs ${b.id}');
        }
      }
    }
  });

  test('every engine paints at several charge levels without throwing', () {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    for (final p in kWorlds) {
      final w = World.create(p);
      for (final c in [0.0, 0.5, 1.0]) {
        w.paint(canvas, const Size(300, 600), 3.2, c, const Offset(0.3, -0.2));
      }
    }
    recorder.endRecording();
  });
}

bool _samePalette(List<Color> a, List<Color> b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
