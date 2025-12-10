import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(EEApp());
}

class EEApp extends StatelessWidget {
  // Palette requested:
  // maroon (dark red), navy (dark blue), dark yellow
  static const Color maroon = Color(0xFF5B0F0F); // deep maroon
  static const Color navy = Color(0xFF071A3A); // deep navy
  static const Color darkYellow = Color(0xFFB8860B); // dark goldenrod

  @override
  Widget build(BuildContext context) {
    final base = ThemeData.dark();
    return MaterialApp(
      title: 'EE Building Navigator',
      theme: base.copyWith(
        scaffoldBackgroundColor: navy,
        primaryColor: maroon,
        appBarTheme: AppBarTheme(
          backgroundColor: maroon,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        colorScheme: base.colorScheme.copyWith(
          primary: maroon,
          secondary: darkYellow,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: maroon,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFF0F2946),
          labelStyle: TextStyle(color: darkYellow),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
