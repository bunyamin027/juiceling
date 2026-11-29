import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/perf.dart';
import '../core/tilt.dart';
import 'world.dart';

/// Live world capped at 30 fps. Optional night dimming after [dimAfter] of no touches.
class WorldView extends StatefulWidget {
  const WorldView({
    super.key,
    required this.preset,
    required this.charge,
    this.dimAfter,
    this.touchTilt = false,
  });

  final WorldPreset preset;
  final ValueListenable<double> charge;
  final Duration? dimAfter;

  /// Dragging a finger also tilts the world (handy on simulators).
  final bool touchTilt;

  @override
  State<WorldView> createState() => _WorldViewState();
}

class _WorldViewState extends State<WorldView> with SingleTickerProviderStateMixin {
  static const _frameTime = Duration(microseconds: 33333);

  late World _world = World.create(widget.preset);
  late final Ticker _ticker;
  final _frame = ValueNotifier<int>(0);
  Duration _last = Duration.zero;
  late double _t = hash(widget.preset.id.codeUnits.fold(0, (a, b) => a * 31 + b) & 0xffff) * 100;
  Offset _touch = Offset.zero;
  bool _dragging = false;
  Timer? _dimTimer;
  bool _dimmed = false;

  Offset get tilt => Tilt.value.value + _touch;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    _armDim();
  }

  void _tick(Duration elapsed) {
    final dt = elapsed - _last;
    if (dt < _frameTime) return;
    _last = elapsed;
    final sec = math.min(dt.inMicroseconds / 1e6, 0.1);
    _t += sec * widget.preset.speedFor(widget.charge.value);
    if (!_dragging) _touch = _touch * 0.94;
    _frame.value++;
  }

  void _armDim() {
    _dimTimer?.cancel();
    final after = widget.dimAfter;
    if (after == null) return;
    _dimTimer = Timer(after, () {
      if (!mounted) return;
      setState(() => _dimmed = true);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _dimmed) _ticker.muted = true;
      });
    });
  }

  void _wake() {
    if (_dimmed) setState(() => _dimmed = false);
    _ticker.muted = false;
    _armDim();
  }

  @override
  void didUpdateWidget(WorldView old) {
    super.didUpdateWidget(old);
    if (old.preset.id != widget.preset.id) _world = World.create(widget.preset);
    if (old.dimAfter != widget.dimAfter) _armDim();
  }

  @override
  void dispose() {
    _dimTimer?.cancel();
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget v = RepaintBoundary(
      child: CustomPaint(painter: _WorldPainter(this), size: Size.infinite, isComplex: true, willChange: true),
    );
    if (widget.touchTilt) {
      v = GestureDetector(
        onPanStart: (_) => _dragging = true,
        onPanEnd: (_) => _dragging = false,
        onPanCancel: () => _dragging = false,
        onPanUpdate: (d) {
          final sz = context.size ?? const Size(1, 1);
          _touch = Offset(
            (_touch.dx + d.delta.dx / sz.width * 3).clamp(-1.0, 1.0),
            (_touch.dy + d.delta.dy / sz.height * 3).clamp(-1.0, 1.0),
          );
        },
        child: v,
      );
    }
    if (widget.dimAfter != null) {
      v = Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _wake(),
        child: Stack(fit: StackFit.expand, children: [
          v,
          IgnorePointer(
            child: AnimatedOpacity(
              opacity: _dimmed ? 0.94 : 0,
              duration: const Duration(seconds: 2),
              child: const ColoredBox(color: Colors.black),
            ),
          ),
        ]),
      );
    }
    return v;
  }
}

class _WorldPainter extends CustomPainter {
  _WorldPainter(this.s) : super(repaint: Listenable.merge([s._frame, s.widget.charge]));

  final _WorldViewState s;

  @override
  void paint(Canvas canvas, Size size) {
    s._world.quality = Perf.quality.value;
    canvas.clipRect(Offset.zero & size);
    s._world.paint(canvas, size, s._t, s.widget.charge.value, s.tilt);
  }

  @override
  bool shouldRepaint(_WorldPainter old) => old.s != s;
}
