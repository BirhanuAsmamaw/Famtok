import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryMaroon = Color.fromARGB(255, 169, 83, 255);
  static const Color accentMaroon = Color.fromARGB(255, 110, 57, 183);
  static const Color backgroundWhite = Color(0xFFF5F5F5);
  static const Color goldAccent = Color(0xFFFFD700);

  static ThemeData get theme => ThemeData(
        primaryColor: primaryMaroon,
        colorScheme: ColorScheme.light(
          primary: primaryMaroon,
          secondary: accentMaroon,
        ),
        scaffoldBackgroundColor: backgroundWhite,
        fontFamily: 'Poppins',
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryMaroon,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: EdgeInsets.symmetric(vertical: 16),
            shadowColor: primaryMaroon.withOpacity(0.3),
            elevation: 8,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: primaryMaroon),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: primaryMaroon, width: 2),
          ),
        ),
      );

  static const TextStyle headlineStyle = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: primaryMaroon,
    letterSpacing: 1.2,
  );

  static const BoxDecoration gradientDecoration = BoxDecoration(
    gradient: LinearGradient(
      colors: [primaryMaroon, accentMaroon],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );
}
