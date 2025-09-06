import 'package:flutter/material.dart';
import 'package:famtok/app_theme.dart';
import 'promotional_offer_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  _HomeContentState createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  String _balance = '\$0'; // Default balance
  bool _isLoading = false; // To handle loading state

  @override
  void initState() {
    super.initState();
    _fetchBalance(); // Fetch balance when the widget is initialized
  }

  // Method to retrieve the JWT token from SharedPreferences
  Future<String?> getJWTToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  // Method to fetch the balance from the API
  Future<void> _fetchBalance() async {
    setState(() => _isLoading = true);

    try {
      // Step 1: Retrieve the JWT token
      final token = await getJWTToken();
      if (token == null) {
        throw Exception('JWT token not found');
      }

      // Step 2: Send the GET request to fetch the balance
      final response = await http.get(
        Uri.parse('http://46.202.178.69/user/balance'),
        headers: {
          'Authorization': 'Bearer $token', // Include the token in the headers
        },
      );

      // Step 3: Handle the response
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final balanceData = responseData['balance']; // Extract the nested balance object
        if (balanceData['success'] == true) {
          final balance = balanceData['balance']; // Extract the balance value
          setState(() => _balance = '\$$balance'); // Update the balance in the UI
        } else {
          throw Exception('Failed to fetch balance: ${balanceData['message']}');
        }
      } else {
        throw Exception('Failed to fetch balance: ${response.statusCode}');
      }
    } catch (e) {
      // // Handle errors
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Error: $e')),
      // );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            _buildWelcomeBanner(),
            const SizedBox(height: 20),
            PromotionalOffersScreen(),
            const SizedBox(height: 20),
            _buildServiceHighlights(context),
            const SizedBox(height: 20),
            _buildBalanceSection(context),
            const SizedBox(height: 20),
            _buildCustomerSupport(context),
            const SizedBox(height: 20),
            _buildUserFeedback(context),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryMaroon,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Column(
        children: [
          const Text(
            'Welcome to FamTok',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Your trusted partner for international calls and top-ups.',
            style: TextStyle(fontSize: 18, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildServiceHighlights(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'Our Services',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildServiceCard(Icons.phone, 'International Calls', () {
                  Navigator.pushNamed(context, '/calls-info');
                }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildServiceCard(Icons.credit_card, 'Top-Up Services', () {
                  Navigator.pushNamed(context, '/topup');
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(IconData icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 5,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Icon(icon, size: 40, color: AppTheme.primaryMaroon),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryMaroon.withOpacity(0.9),
            AppTheme.primaryMaroon,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryMaroon.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(4, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Balance Text
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your Balance',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                _balance, // Display the fetched balance
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          // Recharge Button
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/recharge'); // Direct to /recharge
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white, // Button background color
              foregroundColor: AppTheme.primaryMaroon, // Text color
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15), // Rounded corners
              ),
              elevation: 5, // Shadow effect
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 12), // Padding
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add_circle_outline, size: 18), // Add icon for creativity
                const SizedBox(width: 5),
                const Text(
                  'Recharge',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerSupport(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            'Need Help?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            'Our customer support is available 24/7 to assist you with any issues.',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/contact-us');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryMaroon,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              ' Contact Us ',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserFeedback(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 5,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const Text(
                'We Value Your Feedback!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                'Help us improve by sharing your experience.',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/feedbacks');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryMaroon,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  ' Give Feedback ',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}