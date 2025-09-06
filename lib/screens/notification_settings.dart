// notification_settings.dart
import 'package:flutter/material.dart';
import 'package:famtok/app_theme.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notification Settings',
            style: TextStyle(color: AppTheme.primaryMaroon)),
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: AppTheme.primaryMaroon),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Manage Notifications', style: AppTheme.headlineStyle),
            SizedBox(height: 20),
            SwitchListTile(
              title: Text('Push Notifications'),
              value: true,
              onChanged: (value) {},
            ),
            SwitchListTile(
              title: Text('SMS Alerts'),
              value: false,
              onChanged: (value) {},
            ),
            SwitchListTile(
              title: Text('Email Updates'),
              value: true,
              onChanged: (value) {},
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                iconColor: AppTheme.primaryMaroon,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child:
                  Text('Save Settings', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
