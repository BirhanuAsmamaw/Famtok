import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart' as stripe;
import 'package:http/http.dart' as http;
import 'dart:convert';

class CheckoutScreen extends StatefulWidget {
  final String amount;
  final String paymentMethod;

  const CheckoutScreen({
    super.key, 
    required this.amount, 
    required this.paymentMethod
  });

  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _isLoading = false;
  Map<String, dynamic>? _paymentIntent;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    // Initialize Stripe
    stripe.Stripe.instance.applySettings();
  }

  Future<void> _makePayment() async {
    try {
      setState(() {
        _isLoading = true;
      });

      // 1. Create Payment Intent on the server
      _paymentIntent = await _createPaymentIntent();

      // 2. Initialize Payment Sheet
      await stripe.Stripe.instance.initPaymentSheet(
        paymentSheetParameters: stripe.SetupPaymentSheetParameters(
          paymentIntentClientSecret: _paymentIntent!['client_secret'],
          merchantDisplayName: 'FamTok Softphone',
          style: ThemeMode.system,
        ),
      );

      // 3. Present Payment Sheet
      await stripe.Stripe.instance.presentPaymentSheet();

      // 4. Payment Success
      _showSuccessDialog();
    } catch (e) {
      if (e is stripe.StripeException) {
        _showErrorDialog(e.error.localizedMessage ?? 'An error occurred during payment');
      } else {
        _showErrorDialog(e.toString());
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<Map<String, dynamic>> _createPaymentIntent() async {
    try {
      // Convert amount to cents
      final amountInCents = (double.parse(widget.amount) * 100).round();

      // Replace with your backend API endpoint
      final response = await http.post(
        Uri.parse('YOUR_BACKEND_URL/create-payment-intent'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'amount': amountInCents,
          'currency': 'usd', // Change according to your currency
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw 'Failed to create payment intent. Status: ${response.statusCode}';
      }
    } catch (e) {
      throw 'Failed to create payment intent: $e';
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Payment Successful'),
          content: Text('Your payment of \$${widget.amount} was successful!'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Return to previous screen
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Error'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      '\$${widget.amount}',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Payment Method: ${widget.paymentMethod}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _makePayment,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Pay Now',
                      style: TextStyle(fontSize: 18),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
