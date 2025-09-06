import 'package:flutter/material.dart';
import 'package:famtok/app_theme.dart';
import 'package:webview_flutter/webview_flutter.dart'; // For in-app browser
import 'package:http/http.dart' as http; // For API calls
import 'dart:convert'; // For JSON encoding/decoding

class RechargeScreen extends StatefulWidget {
  const RechargeScreen({super.key});

  @override
  _RechargeScreenState createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  final TextEditingController _amountController = TextEditingController();
  late WebViewController _webViewController; // Controller for WebView
  bool _isLoading = false; // To handle loading state

  @override
  void initState() {
    super.initState();
    // Initialize WebViewController here
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted);
  }

  // Function to fetch the payment link from the API
  Future<String?> _fetchPaymentLink() async {
    setState(() => _isLoading = true);

    try {
      // Prepare the request body
      final body = {
        'email': 'testing@gmail.com', // Replace with the user's email
        'amount': _amountController.text, // Amount entered by the user
        'userId': 'any', // Replace with the user's ID if available
      };

      // Make the POST request to the API
      final response = await http.post(
        Uri.parse('http://46.202.178.69/payments/create-checkout-session'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      // Handle the response
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final paymentLink = responseData['url']; // Extract the payment URL
        return paymentLink;
      } else {
        throw Exception('Failed to fetch payment link: ${response.statusCode}');
      }
    } catch (e) {
      // Handle errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
      return null;
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Function to show the in-app browser popup
  void _showInAppBrowserPopup(BuildContext context, String paymentLink) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height * 0.8,
            child: Column(
              children: [
                // Header with a close button
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryMaroon,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Checkout',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () {
                          Navigator.pop(context); // Close the dialog
                          Navigator.pushReplacementNamed(context, '/home'); // Redirect to home page
                        },
                      ),
                    ],
                  ),
                ),
                // WebView for the payment link
                Expanded(
                  child: WebViewWidget(
                    controller: _webViewController,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    // Load the URL in the WebView
    _webViewController.loadRequest(Uri.parse(paymentLink));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recharge', style: TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.primaryMaroon,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title Section
              Container(
                margin: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'Recharge Your Account',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryMaroon),
                ),
              ),
              Text(
                'Enter the amount you want to recharge.',
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
              const SizedBox(height: 20),

              // Amount Input Field
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Recharge Amount (\$)',
                  labelStyle: TextStyle(color: AppTheme.primaryMaroon),
                  prefixIcon:
                  Icon(Icons.attach_money, color: AppTheme.primaryMaroon),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide:
                    BorderSide(color: AppTheme.primaryMaroon, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade200,
                ),
                style: const TextStyle(fontSize: 18),
                onChanged: (value) {
                  setState(() {}); // Update the state to enable/disable the button
                },
              ),
              const SizedBox(height: 40),

              // Submit Button (Centered)
              Center(
                child: ElevatedButton(
                  onPressed: _amountController.text.isEmpty
                      ? null // Disable button if amount is empty
                      : () async {
                    // Fetch the payment link
                    final paymentLink = await _fetchPaymentLink();
                    if (paymentLink != null) {
                      _showInAppBrowserPopup(context, paymentLink);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 50),
                    backgroundColor: AppTheme.primaryMaroon,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25)),
                    shadowColor: AppTheme.primaryMaroon.withOpacity(0.5),
                    elevation: 5,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    'Proceed to Payment',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20), // Add extra space at the bottom
            ],
          ),
        ),
      ),
    );
  }
}