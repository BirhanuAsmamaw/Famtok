import 'package:flutter/material.dart';
import 'package:animated_splash_screen/animated_splash_screen.dart';
// For transition effects
// Import your routes
import 'login_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedSplashScreen(
      splash: 'assets/logo.png', 
      nextScreen: const LoginScreen(), 
      splashTransition:
          SplashTransition.scaleTransition,
      backgroundColor: Colors.white, 
      duration: 3000,
    );
  }
}
