import 'package:flutter/material.dart';
import 'package:famtok/app_theme.dart';
import 'package:famtok/routes.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'dart:async';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';


class OTPVerificationScreen extends StatefulWidget {
  const OTPVerificationScreen({super.key});

  @override
  _OTPVerificationScreenState createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends State<OTPVerificationScreen>
    with SingleTickerProviderStateMixin {
  late String phoneNumber;
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  int _secondsRemaining = 30;
  late Timer _timer;
  bool _isLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Get arguments from Navigator
    final args = ModalRoute.of(context)?.settings.arguments as Map?;

    if (args != null && args.containsKey('phoneNumber')) {
      phoneNumber = args['phoneNumber'];
    } else {
      phoneNumber = 'Unknown Number'; // Fallback if not provided
    }
  }
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
    _startCountdown();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  Future<bool> _verifyOTP(String otp) async {
    setState(() => _isLoading = true);
    final String apiUrl = "http://46.202.178.69/auth/verify-otp"; // Your backend URL
    final Map<String, String> body = {
      "phoneNumber": phoneNumber,
      "otp": otp,
    };

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        if (responseBody['token'] != null) {
          // Save JWT token to Shared Preferences
          SharedPreferences prefs = await SharedPreferences.getInstance();
          prefs.setString('jwt_token', responseBody['token']);

          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<String?> getJWTToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }


  @override
  void dispose() {
    _controller.dispose();
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated Background
          Positioned.fill(child: AnimatedBackground()),

          Padding(
            padding: const EdgeInsets.all(32),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: AppTheme.primaryMaroon),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(height: 20),
                  Text('Verify OTP', style: AppTheme.headlineStyle),
                  const SizedBox(height: 10),
                  const Text(
                    'Enter the 6-digit code sent to your number',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 40),
                  SlideTransition(
                    position: _slideAnimation,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: PinCodeTextField(
                        appContext: context,
                        length: 6,
                        animationType: AnimationType.fade,
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          borderRadius: BorderRadius.circular(10),
                          fieldHeight: 50,
                          fieldWidth: 45,
                          activeFillColor: Colors.white,
                          activeColor: AppTheme.primaryMaroon,
                          selectedColor: AppTheme.primaryMaroon,
                          inactiveColor: Colors.grey[300],
                        ),
                        animationDuration: const Duration(milliseconds: 300),
                        enableActiveFill: true,
                        keyboardType: TextInputType.number,
                        onCompleted: (value) async {
                          if (await _verifyOTP(value)) {
                            Navigator.pushNamed(context, AppRoutes.nameEmail);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Invalid OTP')),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Center(
                    child: _secondsRemaining > 0
                        ? Column(
                      children: [
                        SizedBox(
                          width: 50,
                          height: 50,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CircularProgressIndicator(
                                value: 1 - (_secondsRemaining / 30),
                                valueColor:
                                AlwaysStoppedAnimation(AppTheme.primaryMaroon),
                                backgroundColor: Colors.grey[300],
                                strokeWidth: 4,
                              ),
                              Center(
                                child: Text(
                                  '$_secondsRemaining',
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Resend Code in $_secondsRemaining s',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    )
                        : TextButton(
                      onPressed: () {
                        setState(() {
                          _secondsRemaining = 30;
                          _startCountdown();
                        });
                      },
                      child: Text(
                        'Resend Code',
                        style: TextStyle(
                            color: AppTheme.primaryMaroon, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            const Opacity(
              opacity: 0.8,
              child: ModalBarrier(dismissible: false, color: Colors.black),
            ),
          if (_isLoading)
            Center(
              child: CircularProgressIndicator(color: AppTheme.primaryMaroon),
            ),
        ],
      ),
    );
  }
}

// Animated Background with Moving Objects
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});

  @override
  _AnimatedBackgroundState createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  List<Offset> _positions = [];
  final double _movementRange = 1.0; // Reduced movement range for slower movement

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10), // Slower animation duration
    )..repeat(reverse: true);
    // Generate random initial positions for moving objects
    _positions = List.generate(5, (index) {
      return Offset(Random().nextDouble() * 400, Random().nextDouble() * 800);
    });
    _controller.addListener(() {
      setState(() {
        _positions = _positions.map((offset) {
          // Smooth oscillating movement
          return Offset(
            offset.dx + sin(_controller.value * 2 * pi) * _movementRange,
            offset.dy + cos(_controller.value * 2 * pi) * _movementRange,
          );
        }).toList();
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: BackgroundPainter(_positions),
    );
  }
}

// Custom Painter for Background
class BackgroundPainter extends CustomPainter {
  final List<Offset> positions;

  BackgroundPainter(this.positions);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primaryMaroon.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    for (var position in positions) {
      canvas.drawCircle(position, 20, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}