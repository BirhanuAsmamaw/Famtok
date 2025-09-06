import 'package:flutter/material.dart';
import 'package:famtok/app_theme.dart';
import 'package:flag/flag.dart';

class InternationalCallsScreen extends StatelessWidget {
  static const List<Map<String, dynamic>> _callPackages = [
    {
      'country': 'Ethiopia',
      'code': 'ET',
      'minutes': 30,
      'price': '\$5',
      'bonus': '+5 Free Minutes'
    },
    {
      'country': 'Nigeria',
      'code': 'NG',
      'minutes': 20,
      'price': '\$10',
      'bonus': '+2 Free Minutes'
    },
    {
      'country': 'India',
      'code': 'IN',
      'minutes': 60,
      'price': '\$15',
      'bonus': '+10 Free Minutes'
    },
    {
      'country': 'United States',
      'code': 'US',
      'minutes': 45,
      'price': '\$12',
      'bonus': '+5 Free Minutes'
    },
  ];

  const InternationalCallsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('International Plans',
            style: TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.primaryMaroon,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, AppTheme.backgroundWhite],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Global Calling Packages',
                style: AppTheme.headlineStyle
                    .copyWith(color: AppTheme.primaryMaroon, fontSize: 24)),
            const SizedBox(height: 25),
            ..._callPackages.map((package) => _buildCountryCard(package)),
          ],
        ),
      ),
    );
  }

  Widget _buildCountryCard(Map<String, dynamic> package) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(31, 255, 251, 251),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {},
          child: Column(
            children: [
              // Flag Section
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.primaryMaroon.withOpacity(0.1),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Center(
                  child: Flag.fromString(
                    package['code'],
                    height: 60,
                    width: 90,
                    borderRadius: 10,
                  ),
                ),
              ),

              // Details Section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          package['country'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryMaroon,
                          ),
                        ),
                        Text(
                          package['price'],
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryMaroon,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    _buildDetailRow(
                        'Call Duration:', '${package['minutes']} minutes'),
                    _buildDetailRow('Special Offer:', package['bonus']),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryMaroon,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: () {},
                        child: const Text('Buy Package',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text('$label ',
              style: TextStyle(
                  color: Colors.grey[600], fontWeight: FontWeight.w500)),
          Text(value,
              style: const TextStyle(
                  color: AppTheme.primaryMaroon, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
