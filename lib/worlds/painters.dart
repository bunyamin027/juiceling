import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'shader_cache.dart';
import 'world.dart';

/// Renders a fragment shader offscreen at reduced resolution, then scales it up.
/// Keeps raymarching affordable at 30 fps on retina screens.
class ShaderPass {
  ShaderPass(this.name);

  final String name;
  ui.FragmentShader? _shader;

  static double _scale(double quality) {
    final views = ui.PlatformDispatcher.instance.views;
    final dpr = views.isEmpty ? 2.0 : views.first.devicePixelRatio;
    return dpr * (quality >= 1 ? 0.7 : 0.45);
  }

  bool draw(Canvas canvas, Size s, WorldFrame f) {
    final sh = _shader ??= ShaderCache.shader(name);
    if (sh == null) return false;
    final k = _scale(f.quality);
    final iw = math.max(1, (s.width * k).round());
    final ih = math.max(1, (s.height * k).round());
    var i = 0;
    void put(double v) => sh.setFloat(i++, v);
    put(iw.toDouble());
    put(ih.toDouble());
    put(f.t);
    // The battery must show the real level, whatever its charge rule.
    put(showsLevel(f.p.engine) ? f.charge : f.amount);
    put(f.glow);
    put(f.tilt.dx);
    put(f.tilt.dy);
    put(f.p.shapeSet.toDouble());
    for (var c = 0; c < 4; c++) {
      final col = f.c(c);
      put(col.r);
      put(col.g);
      put(col.b);
    }
    final rec = ui.PictureRecorder();
    Canvas(rec).drawRect(Rect.fromLTWH(0, 0, iw.toDouble(), ih.toDouble()), Paint()..shader = sh);
    final pic = rec.endRecording();
    final img = pic.toImageSync(iw, ih);
    pic.dispose();
    canvas.drawImageRect(img, Rect.fromLTWH(0, 0, iw.toDouble(), ih.toDouble()), Offset.zero & s,
        Paint()..filterQuality = FilterQuality.medium);
    img.dispose();
    return true;
  }
}

/// Worlds that display the exact battery level (cells, needle) ignore the charge rule.
bool showsLevel(Engine e) => !const {Engine.growth, Engine.orbit, Engine.voxel, Engine.parallax}.contains(e);

class ShaderWorld extends World {
  ShaderWorld(super.preset, String program) : _pass = ShaderPass(program);

  final ShaderPass _pass;

  @override
  void draw(Canvas canvas, Size s, WorldFrame f) {
    if (!_pass.draw(canvas, s, f)) fillBg(canvas, s, f.c(0), f.c(1));
  }
}

/// Speedometer: shader dial plus numeric labels drawn on top.
class GaugeWorld extends ShaderWorld {
  GaugeWorld(WorldPreset p) : super(p, 'gauge');

  final _labels = <int, TextPainter>{};
  double _fontSize = 0;

  @override
  void draw(Canvas canvas, Size s, WorldFrame f) {
    super.draw(canvas, s, f);
    final md = math.min(s.width, s.height);
    final fs = md * 0.042;
    if (fs != _fontSize) {
      _labels.clear();
      _fontSize = fs;
    }
    final sweep = (preset.shapeSet % 2 == 0 ? 270 : 240) * math.pi / 180;
    final a0 = math.pi / 2 + sweep / 2;
    final center = Offset(s.width / 2, s.height / 2 + 0.04 * md);
    final tilt = f.tilt * 0.025;
    for (var i = 0; i <= 10; i++) {
      final lit = i / 10 <= f.charge + 0.001;
      final key = i * 2 + (lit ? 1 : 0);
      final tp = _labels.putIfAbsent(key, () {
        final col = lit ? tint(f.c(3), 0.3) : Colors.white38;
        return TextPainter(
          text: TextSpan(
            text: '${i * 10}',
            style: TextStyle(
              fontSize: fs,
              fontWeight: FontWeight.w800,
              fontStyle: FontStyle.italic,
              color: col,
              shadows: lit ? [Shadow(color: f.c(3), blurRadius: 10)] : null,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
      });
      final a = a0 - i / 10 * sweep;
      final r = 0.215 * md;
      final pos = center + Offset(math.cos(a) * r, -math.sin(a) * r) - Offset(tilt.dx, -tilt.dy) * r;
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }
  }
}
