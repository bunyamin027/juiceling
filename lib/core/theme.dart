import 'package:flutter/material.dart';

class AppTheme {
  static const seed = Color(0xFF39E6A0);

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: seed,
        scaffoldBackgroundColor: Colors.black,
      );
}
