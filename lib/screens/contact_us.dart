// contact_us.dart
import 'package:flutter/material.dart';
import 'package:famtok/app_theme.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text('Contact Us', style: TextStyle(color: AppTheme.primaryMaroon)),
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: AppTheme.primaryMaroon),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Get in Touch', style: AppTheme.headlineStyle),
            SizedBox(height: 20),
            Text(
              'Email:',
            ),
            SizedBox(height: 5),
            Text('support@famtok.com',
                style: TextStyle(fontSize: 16, color: Colors.blue)),
            SizedBox(height: 20),
            Text(
              'Phone:',
            ),
            SizedBox(height: 5),
            Text('+1-800-123-4567',
                style: TextStyle(fontSize: 16, color: Colors.blue)),
            SizedBox(height: 20),
            Text(
              'Address:',
            ),
            SizedBox(height: 5),
            Text('123 Main Street, DC, NC', style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                iconColor: AppTheme.primaryMaroon,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(' Send an Email ',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
