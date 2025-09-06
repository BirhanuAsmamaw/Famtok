import 'dart:math';
import 'package:flutter/material.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:famtok/app_theme.dart';
import 'package:famtok/routes.dart'; // Import route constants
import 'package:http/http.dart' as http;
import 'dart:convert';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  final _phoneController = TextEditingController();
  String _countryCode = '+1';
  bool _isPhoneNumberValid = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _phoneController.addListener(_validatePhoneNumber);
  }

  void _validatePhoneNumber() {
    final phoneNumber = _countryCode + _phoneController.text;

    // Define a regex pattern for phone number validation
    final phoneRegex = RegExp(r'^\+[1-9]\d{1,14}$');

    setState(() {
      _isPhoneNumberValid = phoneRegex.hasMatch(phoneNumber);
    });
  }

  Future<void> _sendPhoneNumber() async {
    final String apiUrl = "http://46.202.178.69/auth/request-otp"; // Your backend URL
    final Map<String, String> body = {
      "phoneNumber": _phoneController.text,
      "countryCode": _countryCode,
    };

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        // Handle success response
        Navigator.pushNamed(
          context,
          AppRoutes.otpVerification,
          arguments: {'phoneNumber': body['phoneNumber']},
        );
      } else {
        // Handle error response
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to send phone number")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Network error. Please try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(decoration: AppTheme.gradientDecoration),
          Positioned(
            top: 50,
            left: 30 + 20 * sin(_controller.value * pi),
            child: _floatingIcon(Icons.phone, Colors.white.withOpacity(0.2)),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Hero(
                    tag: 'app-logo',
                    child: Material(
                      color: Colors.transparent,
                      child: Column(
                        children: [
                          Text(
                            'FamTok',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                              shadows: [Shadow(color: Colors.black38, blurRadius: 10)],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Reliable international calling and mobile top-up in one place.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white70, fontSize: 16),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Enter your phone number to start.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white70, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  Card(
                    elevation: 10,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CountryCodePicker(
                                onChanged: (code) => _countryCode = code.dialCode!,
                                initialSelection: 'US',
                                favorite: ['+1', 'US'],
                                textStyle: TextStyle(color: AppTheme.primaryMaroon),
                                flagWidth: 30,
                                showFlag: true,
                                showFlagDialog: true,
                                padding: EdgeInsets.zero,
                              ),
                              Expanded(
                                child: TextFormField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  style: const TextStyle(fontSize: 18),
                                  decoration: InputDecoration(
                                    hintText: 'Phone Number',
                                    border: InputBorder.none,
                                    prefixIcon: Icon(Icons.phone, color: AppTheme.primaryMaroon),
                                    errorText: _isPhoneNumberValid || _phoneController.text.isEmpty
                                        ? null
                                        : 'Invalid phone number',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.arrow_forward, color: Colors.white),
                            label: const Text('Continue', style: TextStyle(fontSize: 18, color: Colors.white)),
                            onPressed: _isPhoneNumberValid ? _sendPhoneNumber : null,
                            style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _floatingIcon(IconData icon, Color color) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 10 * sin(_controller.value * pi)),
          child: Icon(icon, size: 50, color: color),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _phoneController.removeListener(_validatePhoneNumber);
    _phoneController.dispose();
    super.dispose();
  }
}
