import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

const kShaders = ['juice', 'butterfly', 'hourglass', 'rocket', 'moon', 'reactor', 'battery', 'plasma', 'gauge', 'lava', 'hearts', 'bolt'];

class ShaderCache {
  static final _programs = <String, ui.FragmentProgram>{};

  static Future<void> load() async {
    for (final name in kShaders) {
      try {
        _programs[name] = await ui.FragmentProgram.fromAsset('shaders/$name.frag');
      } catch (e) {
        debugPrint('Shader $name failed: $e');
      }
    }
  }

  static ui.FragmentShader? shader(String name) => _programs[name]?.fragmentShader();
}
