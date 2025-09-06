import 'package:flutter/material.dart';
import 'dart:async';

class PromotionalOffersScreen extends StatefulWidget {
  const PromotionalOffersScreen({super.key});

  @override
  _PromotionalOffersScreenState createState() => _PromotionalOffersScreenState();
}

class _PromotionalOffersScreenState extends State<PromotionalOffersScreen> {
  // List of promotional offers
  final List<Map<String, dynamic>> _promotions = [
    {
      'title': 'Limited Time Offer!',
      'description': 'Get 20% off on your first international call. Use code FIRSTCALL20 at checkout.',
    },
    {
      'title': 'Refer & Earn',
      'description': 'Invite a friend and get \$10 credit when they recharge for the first time.',
    },
    {
      'title': 'Double Minutes Weekend',
      'description': 'Enjoy double talk time this weekend on all international calls.',
    },
    {
      'title': 'Special Holiday Deal',
      'description': 'Recharge \$20 or more and get an extra \$5 bonus credit.',
    },
  ];

  int _currentOfferIndex = 0;

  late Timer _timer;

  @override
  void initState() {
    super.initState();
    // Start a timer to rotate offers every 5 seconds
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      setState(() {
        _currentOfferIndex = (_currentOfferIndex + 1) % _promotions.length;
      });
    });
  }

  @override
  void dispose() {
    // Cancel the timer when the widget is disposed
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _buildPromotionalOffers(context);
  }

  Widget _buildPromotionalOffers(BuildContext context) {
    final currentOffer = _promotions[_currentOfferIndex];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            currentOffer['title'],
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red.shade700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            currentOffer['description'],
            style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}