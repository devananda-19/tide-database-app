import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: const Color(0xFF006D77), // Deep Coastal Teal (Waves)
      scaffoldBackgroundColor: const Color(0xFFEDF6F9), // Soft Seafoam White (Sandy/Foam)
      cardColor: const Color(0xFFFFFFFF), // Pure White Task Boxes
      
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF006D77),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF006D77),
        secondary: Color(0xFF83C5BE), // Light Aqua Accent
        surface: Color(0xFFFFFFFF),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: const Color(0xFF83C5BE), // Shimmering Light Aqua (Moonlit water)
      scaffoldBackgroundColor: const Color(0xFF0B1D28), // Deep Ocean Midnight (Deep Water)
      cardColor: const Color(0xFF142B3B), // Tide Pool Blue (Sleek Dark Task Box)
      
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF07141C), // Deepest trench color
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF83C5BE),
        secondary: Color(0xFF006D77),
        surface: Color(0xFF142B3B),
      ),
    );
  }
}