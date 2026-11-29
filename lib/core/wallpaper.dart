import 'dart:io';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../worlds/painters.dart';
import '../worlds/world.dart';

/// Android live wallpaper: hands the chosen world to the native WallpaperService.
class LiveWallpaper {
  static const _channel = MethodChannel('juiceling/automation');

  static bool get supported => Platform.isAndroid;

  static String _hex(Color c) => (c.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0');

  /// Stores [p] for the wallpaper service, then opens the system preview to apply it.
  static Future<bool> set(WorldPreset p) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('wp_shader', kEngineShader[p.engine]!);
    await prefs.setString('wp_palette', p.palette.map(_hex).join(','));
    await prefs.setInt('wp_variant', p.shapeSet);
    await prefs.setInt('wp_motion', p.motion);
    await prefs.setInt('wp_rule', p.chargeRule.index);
    await prefs.setBool('wp_exact', showsLevel(p.engine));
    try {
      return await _channel.invokeMethod<bool>('setLiveWallpaper') ?? false;
    } catch (_) {
      return false;
    }
  }
}
