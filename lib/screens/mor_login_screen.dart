import 'package:flutter/material.dart';
import 'package:famtok/app_theme.dart';
import 'dart:math';
import 'package:xml/xml.dart';
import 'package:provider/provider.dart';
import 'package:famtok/services/mor_api_services.dart'; 
import 'package:famtok/providers/auth_provider.dart'; 

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _isUsernameValid = false;
  bool _isPasswordValid = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    _usernameController.addListener(_validateInputs);
    _passwordController.addListener(_validateInputs);
  }

  void _validateInputs() {
    setState(() {
      _isUsernameValid = _usernameController.text.trim().isNotEmpty;
      _isPasswordValid = _passwordController.text.trim().isNotEmpty;
    });
  }

  // Method to perform login using the MOR API service.
  Future<void> _performLogin() async {
    setState(() {
      _isLoading = true;
    });

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    final apiService = MorApiServices();

    try {
      final response = await apiService.login(username: username, password: password);
      if (response.statusCode == 200) {
        final xmlDocument = XmlDocument.parse(response.body);
        final statusElement = xmlDocument.findAllElements('status').first;
        final status = statusElement.text;

        if (status == 'ok') {
          // Successful login. Use AuthProvider to store the user_id.
          final authProvider = Provider.of<AuthProvider>(context, listen: false);
          await authProvider.login(response.body);
          // Navigate to the home screen.
          Navigator.pushNamed(context, '/home');
        } else {
          final errorMessage = xmlDocument
              .findAllElements('status_message')
              .first
              .text;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Login failed: $errorMessage")),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Network error: ${response.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred: $e")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(decoration: AppTheme.gradientDecoration),
          // Floating Animated Icons
          Positioned(
            top: 50,
            left: 30 + 20 * sin(_controller.value * pi),
            child: _floatingIcon(Icons.person, Colors.white.withOpacity(0.2)),
          ),
          Positioned(
            bottom: 100,
            right: 50 + 25 * cos(_controller.value * pi),
            child: _floatingIcon(Icons.lock, Colors.white.withOpacity(0.2)),
          ),
          Positioned(
            top: 200,
            right: 20 + 30 * sin(_controller.value * pi),
            child: _floatingIcon(Icons.vpn_key, Colors.white.withOpacity(0.2)),
          ),
          // Login Content
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // App Title & Description
                  Hero(
                    tag: 'app-logo',
                    child: Material(
                      color: Colors.transparent,
                      child: Column(
                        children: const [
                          Text(
                            'FamTok',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                              shadows: [
                                Shadow(color: Colors.black38, blurRadius: 10)
                              ],
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Reliable international calling and mobile top-up in one place.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white70, fontSize: 16),
                          ),
                          SizedBox(height: 20),
                          Text(
                            'Enter your username and password to start.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white70, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Login Card
                  Card(
                    elevation: 10,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Column(
                        children: [
                          // Username Input
                          TextFormField(
                            controller: _usernameController,
                            keyboardType: TextInputType.text,
                            style: const TextStyle(fontSize: 18),
                            decoration: const InputDecoration(
                              hintText: 'Username',
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.person, color: AppTheme.primaryMaroon),
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Password Input
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            style: const TextStyle(fontSize: 18),
                            decoration: const InputDecoration(
                              hintText: 'Password',
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.lock, color: AppTheme.primaryMaroon),
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Continue Button
                          ElevatedButton.icon(
                            icon: const Icon(Icons.arrow_forward, color: Colors.white),
                            label: const Text('Continue', style: TextStyle(fontSize: 18, color: Colors.white)),
                            onPressed: (_isUsernameValid && _isPasswordValid && !_isLoading)
                                ? _performLogin
                                : null,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                            ),
                          ),
                          if (_isLoading)
                            const Padding(
                              padding: EdgeInsets.only(top: 10),
                              child: CircularProgressIndicator(),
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

  // Floating Icon Widget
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
    _usernameController.removeListener(_validateInputs);
    _passwordController.removeListener(_validateInputs);
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
