import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../features/home/charge_hud.dart';
import '../l10n/app_localizations.dart';
import '../worlds/presets.dart';
import '../worlds/world.dart';
import '../worlds/world_view.dart';

/// Debug-only store screenshot generator (roadmap phase 12).
/// Run: `flutter run -d SIMULATOR --dart-define=SHOTS=/abs/output/dir`
/// Writes `out/target/lang/0N.png` at exact store pixel sizes, then prints "SHOTS DONE".

const _langs = ['en', 'tr', 'de', 'fr', 'ar'];

class _Target {
  const _Target(this.name, this.w, this.h, this.ratio, this.android, [this.phoneAspect]);
  final String name;
  final int w, h;
  final double ratio;
  final bool android;
  final double? phoneAspect;
}

const _targets = [
  _Target('ios_6.9', 1320, 2868, 3, false),
  _Target('ios_6.3', 1206, 2622, 3, false),
  _Target('ios_6.5', 1284, 2778, 3, false),
  _Target('android_phone', 1080, 1920, 3, true),
  _Target('ios_duo', 1398, 2034, 3, false, 1.42),
];

const _captions = <String, List<String>>{
  // 1 world, 2 lock screen / auto-open, 3 collage, 4 auto-open / live wallpaper, 5 widgets / big %, 6 rewards
  'en': [
    'Your phone is a world.\nCharging feeds it.',
    'Your charge on the\nLock Screen',
    '110 living worlds',
    'Opens by itself\nwhen you plug in',
    'Battery widgets\n& StandBy',
    'Healthy charging\nunlocks new worlds',
  ],
  'tr': [
    'Telefonun bir dünya.\nŞarj onu besler.',
    'Şarjın kilit\nekranında',
    '110 canlı dünya',
    'Şarja takınca\nkendiliğinden açılır',
    'Pil widget\'ları\nve Bekleme modu',
    'Sağlıklı şarj\nyeni dünyalar açar',
  ],
  'de': [
    'Dein Handy ist eine Welt.\nLaden lässt sie leben.',
    'Dein Akku auf dem\nSperrbildschirm',
    '110 lebendige Welten',
    'Startet von selbst\nbeim Einstecken',
    'Akku-Widgets\n& StandBy',
    'Gesundes Laden\nschaltet Welten frei',
  ],
  'fr': [
    'Ton téléphone est un monde.\nLa charge le nourrit.',
    'Ta charge sur\nl\'écran verrouillé',
    '110 mondes vivants',
    'S\'ouvre tout seul\nquand tu branches',
    'Widgets batterie\n& mode En veille',
    'La recharge saine\ndébloque des mondes',
  ],
  'ar': [
    'هاتفك عالم.\nوالشحن يغذّيه.',
    'شحنك على\nشاشة القفل',
    '110 عالمًا حيًّا',
    'يفتح وحده\nعند توصيل الشاحن',
    'ودجت البطارية\nووضع الاستعداد',
    'الشحن الصحي\nيفتح عوالم جديدة',
  ],
};

const _androidCaptions = <String, Map<int, String>>{
  'en': {1: 'Opens by itself\nwhen you plug in', 3: 'Set it as your\nlive wallpaper', 4: 'Big, glowing\nbattery percentage'},
  'tr': {1: 'Şarja takınca\nkendiliğinden açılır', 3: 'Canlı duvar\nkağıdı yap', 4: 'Büyük, parlayan\npil yüzdesi'},
  'de': {1: 'Startet von selbst\nbeim Einstecken', 3: 'Als Live-Hintergrund\nfestlegen', 4: 'Große, leuchtende\nAkkuanzeige'},
  'fr': {1: 'S\'ouvre tout seul\nquand tu branches', 3: 'En fond d\'écran\nanimé', 4: 'Grand pourcentage\nde batterie lumineux'},
  'ar': {1: 'يفتح وحده\nعند توصيل الشاحن', 3: 'اجعله خلفية\nمتحركة', 4: 'نسبة بطارية\nكبيرة ومتوهجة'},
};

WorldPreset _pick(Engine e, [Collection? c]) {
  final now = DateTime.now();
  final open = kWorlds.where((w) => w.engine == e && w.isUnlocked(now)).toList();
  return open.firstWhere((w) => w.collection == c, orElse: () => open.first);
}

class ScreenshotStudio extends StatefulWidget {
  const ScreenshotStudio({super.key, required this.out});
  final String out;

  @override
  State<ScreenshotStudio> createState() => _ScreenshotStudioState();
}

class _ScreenshotStudioState extends State<ScreenshotStudio> {
  final _key = GlobalKey();
  Widget _current = const SizedBox();
  Size _logical = const Size(440, 956);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _shot(Size logical, double ratio, Widget w, String path, {int settleMs = 1600}) async {
    setState(() {
      _logical = logical;
      _current = w;
    });
    await Future<void>.delayed(Duration(milliseconds: settleMs));
    final rb = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await rb.toImage(pixelRatio: ratio);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    final f = File(path)..createSync(recursive: true);
    await f.writeAsBytes(data!.buffer.asUint8List());
    debugPrint('SHOT ${img.width}x${img.height} $path');
  }

  Future<void> _run() async {
    const only = String.fromEnvironment('SHOTS_ONLY');
    for (final t in _targets) {
      if (only.isNotEmpty && !only.split(',').contains(t.name)) continue;
      final logical = Size(t.w / t.ratio, t.h / t.ratio);
      for (final lang in _langs) {
        for (var i = 0; i < 6; i++) {
          await _shot(logical, t.ratio, _Localized(lang: lang, child: _Frame(index: i, lang: lang, android: t.android, phoneAspect: t.phoneAspect)),
              '${widget.out}/${t.name}/$lang/0${i + 1}.png');
        }
      }
    }
    if (only.isEmpty || only.contains('feature')) {
      for (final lang in _langs) {
        await _shot(const Size(512, 250), 2, _Localized(lang: lang, child: _FeatureGraphic(lang: lang)),
            '${widget.out}/android_feature/$lang/feature_1024x500.png');
      }
    }
    if (only.isEmpty || only.contains('banner')) {
      for (final lang in _langs) {
        await _shot(const Size(1280, 1646 / 3), 3, _Localized(lang: lang, child: _Banner(lang: lang, panels: 7)),
            '${widget.out}/ios_header/$lang/header_3840x1646.png');
        await _shot(const Size(960, 640), 2, _Localized(lang: lang, child: _Banner(lang: lang, panels: 3)),
            '${widget.out}/ios_search/$lang/search_1920x1280.png');
      }
    }
    debugPrint('SHOTS DONE');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: FittedBox(
            child: RepaintBoundary(
              key: _key,
              child: SizedBox.fromSize(size: _logical, child: MediaQuery(
                data: MediaQueryData(size: _logical, padding: EdgeInsets.zero),
                child: _current,
              )),
            ),
          ),
        ),
      ),
    );
  }
}

class _Localized extends StatelessWidget {
  const _Localized({required this.lang, required this.child});
  final String lang;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Localizations(
      locale: Locale(lang),
      delegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      child: Builder(builder: (context) => Material(type: MaterialType.transparency, child: child)),
    );
  }
}

/// Caption on top, phone below.
class _Frame extends StatelessWidget {
  const _Frame({required this.index, required this.lang, required this.android, this.phoneAspect});
  final int index;
  final String lang;
  final bool android;
  final double? phoneAspect;

  static final _worlds = [
    _pick(Engine.geometry, Collection.crystal),
    _pick(Engine.sky, Collection.cosmos),
    null,
    _pick(Engine.voxel, Collection.neon),
    _pick(Engine.liquid, Collection.sunset),
    _pick(Engine.orbit, Collection.forest),
  ];

  @override
  Widget build(BuildContext context) {
    final caption = (android ? _androidCaptions[lang]![index] : null) ?? _captions[lang]![index];
    final accent = (_worlds[index] ?? _pick(Engine.city)).palette[3];
    final phone = switch (index) {
      0 => _Show(preset: _worlds[0]!, level: 0.83),
      1 => android ? _Show(preset: _pick(Engine.city, Collection.cosmos), level: 0.47, plugBanner: true) : _LockScreen(preset: _worlds[1]!),
      2 => const _Collage(),
      3 => android ? _Wallpaper(preset: _pick(Engine.parallax, Collection.candy)) : _Show(preset: _worlds[3]!, level: 0.62, plugBanner: true),
      4 => android ? _Show(preset: _pick(Engine.wave, Collection.neon), level: 0.91) : const _Widgets(),
      _ => _Rewards(preset: _worlds[5]!),
    };
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      return Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.35),
            radius: 1.2,
            colors: [Color.lerp(accent, Colors.black, 0.55)!, const Color(0xFF05060A)],
          ),
        ),
        child: Column(children: [
          SizedBox(height: c.maxHeight * 0.06),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: w * 0.07),
            child: SizedBox(
              height: c.maxHeight * 0.13,
              child: FittedBox(
                child: Text(caption,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: w * 0.085,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.5,
                      shadows: [Shadow(color: accent.withValues(alpha: 0.8), blurRadius: 30)],
                    )),
              ),
            ),
          ),
          SizedBox(height: c.maxHeight * 0.035),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: _Phone(width: w * (phoneAspect != null ? 0.84 : 0.78), android: android, aspect: phoneAspect, child: phone),
            ),
          ),
        ]),
      );
    });
  }
}

class _Phone extends StatelessWidget {
  const _Phone({required this.width, required this.android, required this.child, this.aspect});
  final double? aspect;
  final double width;
  final bool android;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final h = width * (aspect ?? (android ? 2.0 : 2.16));
    final r = width * (android ? 0.09 : 0.14);
    return Container(
      width: width,
      height: h,
      padding: EdgeInsets.all(width * 0.03),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1C22),
        borderRadius: BorderRadius.circular(r),
        border: Border.all(color: const Color(0xFF3A3D46), width: 2),
        boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 40, offset: Offset(0, 20))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r * 0.82),
        child: MediaQuery(
          data: MediaQueryData(size: Size(width * 0.94, h - width * 0.06)),
          child: Stack(fit: StackFit.expand, children: [
            child,
            if (!android)
              Align(
                alignment: const Alignment(0, -0.975),
                child: Container(
                  width: width * 0.3,
                  height: width * 0.085,
                  decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(width)),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

class _Show extends StatelessWidget {
  const _Show({required this.preset, required this.level, this.plugBanner = false});
  final WorldPreset preset;
  final double level;
  final bool plugBanner;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final v = ValueNotifier<double>(level);
    return LayoutBuilder(builder: (context, c) {
      final s = math.min(c.maxWidth / 390, c.maxHeight / 844);
      return Stack(fit: StackFit.expand, children: [
        WorldView(preset: preset, charge: v),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 0.3, 0.8, 1],
              colors: [Color(0xAA000000), Colors.transparent, Colors.transparent, Color(0x88000000)],
            ),
          ),
        ),
        Positioned(
          top: c.maxHeight * 0.08,
          left: 0,
          right: 0,
          child: Transform.scale(
            scale: s,
            alignment: Alignment.topCenter,
            child: Column(children: [
              const Text('9:41', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.white70, letterSpacing: 1)),
              const SizedBox(height: 4),
              ChargeHud(level: v, accent: preset.palette[3], caption: l.charging),
            ]),
          ),
        ),
        if (plugBanner)
          Positioned(
            bottom: c.maxHeight * 0.06,
            left: c.maxWidth * 0.08,
            right: c.maxWidth * 0.08,
            child: _Glass(
              radius: 22 * s,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16 * s, vertical: 12 * s),
                child: Row(children: [
                  Icon(Icons.power_rounded, color: const Color(0xFF39E6A0), size: 26 * s),
                  SizedBox(width: 10 * s),
                  Expanded(
                    child: Text('Juiceling', style: TextStyle(fontSize: 16 * s, fontWeight: FontWeight.w700)),
                  ),
                  Icon(Icons.bolt_rounded, color: const Color(0xFFFFD23F), size: 22 * s),
                ]),
              ),
            ),
          ),
      ]);
    });
  }
}

class _Glass extends StatelessWidget {
  const _Glass({required this.child, required this.radius});
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: Colors.white24),
            ),
            child: child,
          ),
        ),
      );
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.preset});
  final WorldPreset preset;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final v = ValueNotifier<double>(0.76);
    final accent = preset.palette[3];
    return LayoutBuilder(builder: (context, c) {
      final s = c.maxWidth / 390;
      return Stack(fit: StackFit.expand, children: [
        WorldView(preset: preset, charge: v),
        Container(color: Colors.black26),
        Positioned(
          top: c.maxHeight * 0.1,
          left: 0,
          right: 0,
          child: Column(children: [
            Text('9:41', style: TextStyle(fontSize: 92 * s, fontWeight: FontWeight.w600, height: 1, color: Colors.white)),
          ]),
        ),
        Positioned(
          bottom: c.maxHeight * 0.1,
          left: 14 * s,
          right: 14 * s,
          child: _Glass(
            radius: 26 * s,
            child: Padding(
              padding: EdgeInsets.all(16 * s),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.bolt_rounded, color: const Color(0xFFFFD23F), size: 26 * s),
                  SizedBox(width: 6 * s),
                  Text('Juiceling', style: TextStyle(fontSize: 15 * s, fontWeight: FontWeight.w600, color: Colors.white70)),
                  const Spacer(),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text('76%', style: TextStyle(fontSize: 30 * s, fontWeight: FontWeight.w800, color: accent)),
                  ),
                ]),
                SizedBox(height: 10 * s),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8 * s),
                  child: LinearProgressIndicator(
                    value: 0.76,
                    minHeight: 10 * s,
                    color: accent,
                    backgroundColor: Colors.white12,
                  ),
                ),
                SizedBox(height: 8 * s),
                Text('${l.charging} · ${l.fullIn(l.durM(34))}',
                    style: TextStyle(fontSize: 14 * s, color: Colors.white70)),
              ]),
            ),
          ),
        ),
      ]);
    });
  }
}

class _Collage extends StatelessWidget {
  const _Collage();

  static final _list = [
    _pick(Engine.liquid, Collection.ocean),
    _pick(Engine.city, Collection.cosmos),
    _pick(Engine.voxel, Collection.neon),
    _pick(Engine.parallax, Collection.candy),
    _pick(Engine.physics, Collection.mech),
    _pick(Engine.retro, Collection.retro),
    _pick(Engine.sky, Collection.calm),
    _pick(Engine.wave, Collection.neon),
    _pick(Engine.growth, Collection.forest),
  ];

  @override
  Widget build(BuildContext context) {
    final charges = [0.35, 0.6, 0.8, 0.5, 0.72, 0.9, 0.45, 0.66, 0.55];
    return Container(
      color: const Color(0xFF07080C),
      padding: const EdgeInsets.all(6),
      child: Column(children: [
        for (var r = 0; r < 3; r++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: r < 2 ? 6 : 0),
              child: Row(children: [
                for (var k = 0; k < 3; k++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: k < 2 ? 6 : 0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: WorldView(preset: _list[r * 3 + k], charge: ValueNotifier(charges[r * 3 + k])),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
      ]),
    );
  }
}

class _Wallpaper extends StatelessWidget {
  const _Wallpaper({required this.preset});
  final WorldPreset preset;

  @override
  Widget build(BuildContext context) {
    final v = ValueNotifier<double>(0.68);
    const icons = [
      Color(0xFF4285F4), Color(0xFF34A853), Color(0xFFFBBC05), Color(0xFFEA4335),
      Color(0xFF9C27B0), Color(0xFF00ACC1), Color(0xFFFF7043), Color(0xFF7CB342),
    ];
    return LayoutBuilder(builder: (context, c) {
      final s = c.maxWidth / 390;
      return Stack(fit: StackFit.expand, children: [
        WorldView(preset: preset, charge: v),
        Positioned(
          top: c.maxHeight * 0.07,
          left: 24 * s,
          child: Text('9:41', style: TextStyle(fontSize: 64 * s, fontWeight: FontWeight.w300, color: Colors.white)),
        ),
        Positioned(
          bottom: c.maxHeight * 0.05,
          left: 22 * s,
          right: 22 * s,
          child: Column(children: [
            for (var row = 0; row < 2; row++)
              Padding(
                padding: EdgeInsets.only(bottom: 18 * s),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  for (var i = 0; i < 4; i++)
                    Container(
                      width: 58 * s,
                      height: 58 * s,
                      decoration: BoxDecoration(color: icons[row * 4 + i], shape: BoxShape.circle),
                    ),
                ]),
              ),
            Container(
              height: 50 * s,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(25 * s)),
            ),
          ]),
        ),
      ]);
    });
  }
}

class _Widgets extends StatelessWidget {
  const _Widgets();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = _pick(Engine.geometry, Collection.neon);
    final accent = p.palette[3];
    return LayoutBuilder(builder: (context, c) {
      final s = c.maxWidth / 390;
      Widget ring(double size, double v) => SizedBox(
            width: size,
            height: size,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox.expand(
                child: CircularProgressIndicator(value: v, strokeWidth: size * 0.1, color: accent, backgroundColor: Colors.white12),
              ),
              Icon(Icons.bolt_rounded, color: const Color(0xFFFFD23F), size: size * 0.42),
            ]),
          );
      Widget tile({required double w, required double h, required Widget child}) => Container(
            width: w,
            height: h,
            padding: EdgeInsets.all(14 * s),
            decoration: BoxDecoration(
              color: const Color(0xFF15171D),
              borderRadius: BorderRadius.circular(24 * s),
              boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.35), blurRadius: 24)],
            ),
            child: child,
          );
      final pct = Directionality(
        textDirection: TextDirection.ltr,
        child: Text('83%', style: TextStyle(fontSize: 34 * s, fontWeight: FontWeight.w800, color: Colors.white)),
      );
      return Stack(fit: StackFit.expand, children: [
        WorldView(preset: p, charge: ValueNotifier(0.83)),
        Container(color: Colors.black54),
        Padding(
          padding: EdgeInsets.fromLTRB(20 * s, c.maxHeight * 0.09, 20 * s, 0),
          child: SingleChildScrollView(physics: const NeverScrollableScrollPhysics(), child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              tile(w: 160 * s, h: 160 * s, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ring(56 * s, 0.83),
                const Spacer(),
                pct,
                Text(l.charging, style: TextStyle(fontSize: 13 * s, color: Colors.white60)),
              ])),
              tile(w: 160 * s, h: 160 * s, child: Center(child: ring(110 * s, 0.83))),
            ]),
            SizedBox(height: 18 * s),
            tile(w: 350 * s, h: 160 * s, child: Row(children: [
              ring(100 * s, 0.83),
              SizedBox(width: 18 * s),
              Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                pct,
                Text(l.fullIn(l.durM(18)), style: TextStyle(fontSize: 15 * s, color: Colors.white70)),
              ])),
            ])),
            SizedBox(height: 34 * s),
            // StandBy strip
            Container(
              height: 150 * s,
              decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(24 * s)),
              padding: EdgeInsets.all(14 * s),
              child: Row(children: [
                Expanded(child: Center(child: ring(110 * s, 0.83))),
                Expanded(
                  child: Center(
                    child: Text('9:41', style: TextStyle(fontSize: 54 * s, fontWeight: FontWeight.w700, color: const Color(0xFFFF6A3D))),
                  ),
                ),
              ]),
            ),
          ])),
        ),
      ]);
    });
  }
}

class _Rewards extends StatelessWidget {
  const _Rewards({required this.preset});
  final WorldPreset preset;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return LayoutBuilder(builder: (context, c) {
      final s = c.maxWidth / 390;
      return Container(
        color: const Color(0xFF07080C),
        padding: EdgeInsets.fromLTRB(16 * s, c.maxHeight * 0.08, 16 * s, 16 * s),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            padding: EdgeInsets.all(16 * s),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF103A2A), Color(0xFF0B1F18)]),
              borderRadius: BorderRadius.circular(22 * s),
              border: Border.all(color: const Color(0xFF39E6A0).withValues(alpha: 0.5)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.battery_charging_full_rounded, color: const Color(0xFF39E6A0), size: 26 * s),
                SizedBox(width: 8 * s),
                Expanded(child: Text(l.healthyUnplugsTitle, style: TextStyle(fontSize: 18 * s, fontWeight: FontWeight.w800))),
                Text(l.progressOf(3, 3), style: TextStyle(fontSize: 18 * s, fontWeight: FontWeight.w800)),
              ]),
              SizedBox(height: 12 * s),
              Row(children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 4 * s),
                      height: 54 * s,
                      decoration: BoxDecoration(
                        color: const Color(0xFF39E6A0),
                        borderRadius: BorderRadius.circular(14 * s),
                        boxShadow: const [BoxShadow(color: Color(0x8839E6A0), blurRadius: 16)],
                      ),
                      child: Icon(Icons.bolt_rounded, color: Colors.black, size: 28 * s),
                    ),
                  ),
              ]),
            ]),
          ),
          SizedBox(height: 18 * s),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26 * s),
              child: Stack(fit: StackFit.expand, children: [
                WorldView(preset: preset, charge: ValueNotifier(0.85)),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(18 * s),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black87]),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.lock_open_rounded, color: const Color(0xFFFFD23F), size: 34 * s),
                      SizedBox(height: 6 * s),
                      Text(l.newWorldUnlocked, textAlign: TextAlign.center, style: TextStyle(fontSize: 22 * s, fontWeight: FontWeight.w800)),
                      Text(preset.name, style: TextStyle(fontSize: 16 * s, color: Colors.white70)),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      );
    });
  }
}

class _FeatureGraphic extends StatelessWidget {
  const _FeatureGraphic({required this.lang});
  final String lang;

  @override
  Widget build(BuildContext context) {
    final a = _pick(Engine.geometry, Collection.crystal);
    final b = _pick(Engine.voxel, Collection.neon);
    final tagline = _captions[lang]![0].replaceAll('\n', ' ');
    return Container(
      color: const Color(0xFF05060A),
      child: Row(children: [
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(28, 24, 12, 24),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              ShaderMask(
                shaderCallback: (r) => const LinearGradient(colors: [Color(0xFF39E6A0), Color(0xFF4FC3F7), Color(0xFFB388FF)]).createShader(r),
                child: const FittedBox(child: Text('Juiceling', style: TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: Colors.white, height: 1))),
              ),
              const SizedBox(height: 12),
              Text(tagline, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white, height: 1.2)),
            ]),
          ),
        ),
        Expanded(
          flex: 4,
          child: Row(children: [
            Expanded(child: Transform.rotate(angle: -math.pi / 40, child: WorldView(preset: a, charge: ValueNotifier(0.8)))),
            Expanded(child: Transform.rotate(angle: math.pi / 40, child: WorldView(preset: b, charge: ValueNotifier(0.6)))),
          ]),
        ),
      ]),
    );
  }
}

/// Landscape artwork for the App Store header (wide) and search results asset.
class _Banner extends StatelessWidget {
  const _Banner({required this.lang, required this.panels});
  final String lang;
  final int panels;

  static final _list = [
    _pick(Engine.liquid, Collection.ocean),
    _pick(Engine.voxel, Collection.neon),
    _pick(Engine.city, Collection.cosmos),
    _pick(Engine.geometry, Collection.crystal),
    _pick(Engine.parallax, Collection.candy),
    _pick(Engine.wave, Collection.neon),
    _pick(Engine.sky, Collection.cosmos),
  ];

  @override
  Widget build(BuildContext context) {
    final tagline = _captions[lang]![0].replaceAll('\n', ' ');
    final wide = panels > 3;
    final charges = [0.45, 0.7, 0.55, 0.85, 0.6, 0.9, 0.5];
    return LayoutBuilder(builder: (context, c) {
      final h = c.maxHeight;
      return Container(
        color: const Color(0xFF05060A),
        child: Stack(fit: StackFit.expand, children: [
          Row(children: [
            for (var i = 0; i < panels; i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(h * 0.015),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(h * 0.04),
                    child: WorldView(preset: _list[i], charge: ValueNotifier(charges[i])),
                  ),
                ),
              ),
          ]),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: wide
                  ? const RadialGradient(radius: 0.75, colors: [Color(0xE6000000), Color(0x00000000)])
                  : const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0x00000000), Color(0xEE000000)],
                      stops: [0, 0.45, 1]),
            ),
          ),
          Align(
            alignment: wide ? Alignment.center : const Alignment(0, 0.82),
            child: FractionallySizedBox(
              widthFactor: wide ? 0.42 : 0.86,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                ShaderMask(
                  shaderCallback: (r) => const LinearGradient(colors: [Color(0xFF39E6A0), Color(0xFF4FC3F7), Color(0xFFB388FF)]).createShader(r),
                  child: FittedBox(
                    child: Text('Juiceling', style: TextStyle(fontSize: h * 0.2, fontWeight: FontWeight.w900, color: Colors.white, height: 1)),
                  ),
                ),
                SizedBox(height: h * 0.025),
                FittedBox(
                  child: Text(tagline,
                      style: TextStyle(
                          fontSize: h * 0.07,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          shadows: const [Shadow(color: Colors.black, blurRadius: 12)])),
                ),
              ]),
            ),
          ),
        ]),
      );
    });
  }
}

/// Full-screen reel for the App Store app preview video (recorded from the simulator).
/// Run: `flutter run --dart-define=PREVIEW=1`, then record with `xcrun simctl io <id> recordVideo`.
class PreviewReel extends StatefulWidget {
  const PreviewReel({super.key});

  @override
  State<PreviewReel> createState() => _PreviewReelState();
}

class _PreviewReelState extends State<PreviewReel> with SingleTickerProviderStateMixin {
  static final _worlds = [
    _pick(Engine.geometry, Collection.crystal),
    _pick(Engine.liquid, Collection.ocean),
    _pick(Engine.city, Collection.cosmos),
    _pick(Engine.voxel, Collection.neon),
    _pick(Engine.wave, Collection.neon),
  ];
  static const _seg = 5.0;
  late final _c = AnimationController(vsync: this, duration: Duration(milliseconds: (_seg * _worlds.length * 1000).round()))
    ..addListener(_tick);
  final _level = ValueNotifier<double>(0.18);
  int _i = 0;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(seconds: 6), () {
      debugPrint('REEL START');
      if (mounted) _c.forward();
    });
  }

  void _tick() {
    final t = _c.value * _worlds.length;
    final i = math.min(t.floor(), _worlds.length - 1);
    final f = (t - i).clamp(0.0, 1.0);
    _level.value = 0.18 + 0.12 * i + Curves.easeInOut.transform(f) * 0.3;
    if (i != _i) setState(() => _i = i);
  }

  @override
  void dispose() {
    _c.dispose();
    _level.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = _worlds[_i];
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Builder(builder: (context) {
        final l = AppLocalizations.of(context);
        return Scaffold(
          backgroundColor: Colors.black,
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 600),
            child: Stack(key: ValueKey(p.id), fit: StackFit.expand, children: [
              WorldView(preset: p, charge: _level),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, 0.3, 0.8, 1],
                    colors: [Color(0xAA000000), Colors.transparent, Colors.transparent, Color(0x88000000)],
                  ),
                ),
              ),
              SafeArea(
                child: Column(children: [
                  const SizedBox(height: 8),
                  const Text('9:41', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.white70, letterSpacing: 1)),
                  const SizedBox(height: 4),
                  ChargeHud(level: _level, accent: p.palette[3], caption: l.charging),
                ]),
              ),
            ]),
          ),
        );
      }),
    );
  }
}
