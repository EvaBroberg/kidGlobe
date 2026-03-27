import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryBlue = Color(0xFF4A90D9);
  static const Color oceanBlue = Color(0xFF1B3A5C);
  static const Color landGreen = Color(0xFF5DAE5F);
  static const Color warmYellow = Color(0xFFF5C842);
  static const Color softOrange = Color(0xFFE8915A);
  static const Color gentlePink = Color(0xFFE88BAE);
  static const Color skyBlue = Color(0xFF87CEEB);
  static const Color snowWhite = Color(0xFFF0F4F8);
  static const Color darkText = Color(0xFF2D3436);
  static const Color spaceBlack = Color(0xFF0A0E27);

  static const Map<String, Color> continentColors = {
    'africa': Color(0xFFE8915A),
    'antarctica': Color(0xFFD4E6F1),
    'asia': Color(0xFFF5C842),
    'europe': Color(0xFF7FB3D8),
    'north_america': Color(0xFF5DAE5F),
    'south_america': Color(0xFF82C341),
    'australia': Color(0xFFE88BAE),
  };

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: primaryBlue,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: spaceBlack,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      );

  static Color continentColor(String continentId) =>
      continentColors[continentId] ?? landGreen;

  static const double minTapTarget = 56.0;
  static const double animalCardSize = 80.0;
  static const double backButtonSize = 56.0;

  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 800);
}
