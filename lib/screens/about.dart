// about.dart
import 'package:flutter/material.dart';
import 'package:famtok/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('About FamTok',
            style: TextStyle(color: AppTheme.primaryMaroon)),
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: AppTheme.primaryMaroon),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('FamTok - Your Trusted Partner',
                style: AppTheme.headlineStyle),
            SizedBox(height: 20),
            Text(
              'FamTok provides reliable international calling and top-up services. Our mission is to make global communication easier and more affordable.',
            ),
            SizedBox(height: 20),
            // Text('Our Team', style: AppTheme.headlineStyle),
            // SizedBox(height: 10),
            // Text('CEO: John Doe'),
            // Text('CTO: Jane Smith'),
            // SizedBox(height: 20),
            // Text('Version', style: AppTheme.headlineStyle),
            // SizedBox(height: 10),
            // Text(
            //   'v1.0.0',
            // ),
          ],
        ),
      ),
    );
  }
}
