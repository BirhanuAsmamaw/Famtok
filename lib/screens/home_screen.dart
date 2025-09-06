// home_screen.dart
import 'package:flutter/material.dart';
import 'package:famtok/app_theme.dart';
import 'package:iconsax/iconsax.dart';
import 'settings_screen.dart';
import 'calling_screen.dart';
import 'dial_screen.dart';
import 'home_content.dart';
import 'package:famtok/services/contact_search_delegate.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _dialedNumber = ''; // Changed from final
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeContent(), // New widget for Home Content
      DialScreen(onNumberUpdate: (number) {
        setState(() {
          _dialedNumber = number;
        });
      }),
      // ChatScreen(),
      SettingsScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('FamTok', style: TextStyle(color: AppTheme.primaryMaroon)),
        actions: [
          IconButton(
            icon: Icon(Iconsax.search_normal, color: AppTheme.primaryMaroon),
            onPressed: _searchContacts,
          ),
          // IconButton(
          //   icon: Icon(Iconsax.profile_circle, color: AppTheme.primaryMaroon),
          //   onPressed: _goToProfile,
          // ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          selectedItemColor: AppTheme.primaryMaroon,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          onTap: (index) => setState(() => _currentIndex = index),
          items: [
            BottomNavigationBarItem(icon: Icon(Iconsax.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Iconsax.call), label: 'Dial'),
            // BottomNavigationBarItem(icon: Icon(Iconsax.message), label: 'Chat'),
            BottomNavigationBarItem(
                icon: Icon(Iconsax.setting), label: 'Account'),
          ],
        ),
      ),
    );
  }

  void _searchContacts() async {
    final selectedContact = await showSearch(
      context: context,
      delegate: ContactSearchDelegate(),
    );

    if (selectedContact != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => CallingScreen(
                  displayName: _dialedNumber,
                  phoneNumber: _dialedNumber,
                )),
      );
    }
  }

  void _goToProfile() {
    // Navigate to profile
  }
}
