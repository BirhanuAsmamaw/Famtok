import 'package:flutter/material.dart';
import 'package:famtok/app_theme.dart';
import 'package:famtok/db/database_helper.dart';
import 'package:famtok/routes.dart'; // Import route constants
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http; // For API calls
import 'dart:convert'; // For JSON encoding/decoding

class NameEmailScreen extends StatefulWidget {
  const NameEmailScreen({super.key});

  @override
  _NameEmailScreenState createState() => _NameEmailScreenState();
}

class _NameEmailScreenState extends State<NameEmailScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _contactsAllowed = false;
  bool _isEmailValid = false;
  bool _isLoading = false; // To handle loading state during API call
  final DatabaseHelper dbHelper = DatabaseHelper.instance;
  static final RegExp emailRegExp = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateEmail);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.removeListener(_validateEmail);
    _emailController.dispose();
    super.dispose();
  }

  void _validateEmail() {
    final email = _emailController.text;
    setState(() => _isEmailValid = emailRegExp.hasMatch(email));
  }

  Future<void> _handleContactsAccess(bool value) async {
    if (value) {
      PermissionStatus permission = await Permission.contacts.request();
      if (permission.isGranted) {
        await _fetchAndInsertContacts();
        setState(() => _contactsAllowed = true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contacts access is required')),
        );
      }
    } else {
      setState(() => _contactsAllowed = false);
    }
  }

  Future<String?> getJWTToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<void> _fetchAndInsertContacts() async {
    if (await FlutterContacts.requestPermission()) {
      List<Contact> contacts =
          await FlutterContacts.getContacts(withProperties: true);
      for (var contact in contacts) {
        if (contact.phones.isNotEmpty) {
          await dbHelper.insertContact({
            'name': contact.displayName,
            'phone': contact.phones.first.number,
          });
        }
      }
    }
  }

  // Save user object to SharedPreferences
  Future<void> _saveUserToSharedPreferences(Map<String, dynamic> user) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'user', jsonEncode(user)); // Store user as JSON string
  }

  // API call to populate user data
  Future<void> _populateUser() async {
    setState(() => _isLoading = true);

    try {
      // Get JWT token from shared preferences
      final token = await getJWTToken();
      if (token == null) {
        throw Exception('JWT token not found');
      }

      // Prepare request body
      final body = {
        'token': token,
        'firstName': _firstNameController.text,
        'lastName': _lastNameController.text,
        'email': _emailController.text,
      };

      // Make POST request to the endpoint
      final response = await http.post(
        Uri.parse('http://46.202.178.69/auth/populate-user'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      // Check response status
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['message'] == 'User Registered Successfully') {
          // Save the user object to SharedPreferences
          if (responseData['user'] != null) {
            await _saveUserToSharedPreferences(responseData['user']);
          }

          // Proceed to the next screen
          Navigator.pushNamed(context, AppRoutes.home);
        } else {
          // Show error if the message is not as expected
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${responseData['message']}')));
        }
      } else {
        // Handle server errors
        throw Exception('Failed to populate user: ${response.statusCode}');
      }
    } catch (e) {
      // Handle any errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, AppTheme.backgroundWhite],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: AppTheme.primaryMaroon),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(height: 30),
                Text('Complete Profile', style: AppTheme.headlineStyle),
                const SizedBox(height: 30),
                TextFormField(
                  controller: _firstNameController,
                  decoration: InputDecoration(
                    labelText: 'First Name (optional)',
                    prefixIcon:
                        Icon(Icons.person, color: AppTheme.primaryMaroon),
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _lastNameController,
                  decoration: InputDecoration(
                    labelText: 'Last Name (optional)',
                    prefixIcon:
                        Icon(Icons.person, color: AppTheme.primaryMaroon),
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email*',
                    prefixIcon:
                        Icon(Icons.email, color: AppTheme.primaryMaroon),
                    errorText: _isEmailValid || _emailController.text.isEmpty
                        ? null
                        : 'Please enter a valid email',
                  ),
                ),
                const SizedBox(height: 30),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    color: _contactsAllowed
                        ? Colors.green[50]
                        : const Color.fromARGB(255, 253, 201, 194),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        _contactsAllowed ? Icons.check_circle : Icons.contacts,
                        color: _contactsAllowed
                            ? Colors.green
                            : AppTheme.primaryMaroon,
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _contactsAllowed
                                  ? 'Contacts Access Granted'
                                  : 'Allow Contacts Access',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _contactsAllowed
                                    ? Colors.green
                                    : Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _contactsAllowed,
                        activeColor: AppTheme.primaryMaroon,
                        onChanged: (value) => _handleContactsAccess(value),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _isEmailValid && !_isLoading
                      ? _populateUser // Call the API method
                      : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor:
                        _isEmailValid ? AppTheme.primaryMaroon : Colors.grey,
                  ),
                  child: _isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Finish Setup',
                                style: TextStyle(
                                    fontSize: 18, color: Colors.white)),
                            const SizedBox(width: 10),
                            Icon(Icons.emoji_emotions_outlined,
                                color: Colors.white),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
