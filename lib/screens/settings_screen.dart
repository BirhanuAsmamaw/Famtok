import 'dart:convert';
import 'package:famtok/routes.dart';
import 'package:flutter/material.dart';
import 'package:famtok/app_theme.dart';
import 'package:iconsax/iconsax.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String firstName = 'Loading...';
  String lastName = '';
  String email = 'Loading...';

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  Future<String?> getJWTToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<void> fetchUserData() async {
    String? token = await getJWTToken();
    if (token == null) return;

    final response = await http.get(
      Uri.parse('http://46.202.178.69/user'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        firstName = data['firstName'] ?? 'Unknown';
        lastName = data['lastName'] ?? '';
        email = data['email'] ?? 'No email';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(20),
      children: [
        _ProfileHeader(firstName: firstName, lastName: lastName, email: email),
        /* _SettingsSection(title: 'Account', items: [
          _SettingsItem(
            icon: Iconsax.profile_circle,
            title: 'Profile Settings',
            onTap: () {
              Navigator.pushNamed(context, '/profile-settings');
            },
          ),
          _SettingsItem(
            icon: Iconsax.security_card,
            title: 'Security',
            onTap: () {
              Navigator.pushNamed(context, '/security-settings');
            },
          ),
          _SettingsItem(
            icon: Iconsax.notification,
            title: 'Notifications',
            onTap: () {
              Navigator.pushNamed(context, '/notification-settings');
            },
          ),
        ]), */
        _SettingsSection(title: 'Support', items: [
          // _SettingsItem(icon: Iconsax.support, title: 'Help Center'),
          _SettingsItem(
            icon: Iconsax.info_circle,
            title: 'About FamTok',
            onTap: () {
              Navigator.pushNamed(context, '/about');
            },
          ),
        ]),
        /* _SettingsSection(title: 'Appearance', items: [
          _SettingsItem(
            icon: Iconsax.moon,
            title: 'Dark Mode',
            trailing: Switch(value: false, onChanged: (value) {}),
          ),
        ]), */
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String firstName;
  final String lastName;
  final String email;

  const _ProfileHeader({
    required this.firstName,
    required this.lastName,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      margin: EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: AppTheme.primaryMaroon.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppTheme.primaryMaroon,
            child: Text(
              firstName.isNotEmpty ? firstName[0] : '?',
              style: TextStyle(fontSize: 24, color: Colors.white),
            ),
          ),
          SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$firstName $lastName',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text(email, style: TextStyle(color: Colors.grey)),
            ],
          )
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> items;

  const _SettingsSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Text(
            title,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryMaroon),
          ),
        ),
        ...items,
        Divider(height: 40),
      ],
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsItem({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryMaroon),
      title: Text(title),
      trailing: trailing,
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
    );
  }
}
