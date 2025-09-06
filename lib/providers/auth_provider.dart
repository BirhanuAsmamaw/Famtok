import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:xml/xml.dart';

class AuthProvider with ChangeNotifier {
  final FlutterSecureStorage _storage = FlutterSecureStorage();
  String? _userId;

  String? get userId => _userId;
  bool get isAuthenticated => _userId != null;

 
  Future<void> login(String xmlResponse) async {
    final document = XmlDocument.parse(xmlResponse);
    // Extract the user_id element from the XML.
    _userId = document.findAllElements('user_id').first.text;
    // Save the user_id securely.
    await _storage.write(key: 'user_id', value: _userId);
    notifyListeners();
  }

  /// Attempts auto-login by reading the stored user_id.
  Future<void> tryAutoLogin() async {
    _userId = await _storage.read(key: 'user_id');
    notifyListeners();
  }

  /// Logs out by clearing the stored user_id.
  Future<void> logout() async {
    _userId = null;
    await _storage.delete(key: 'user_id');
    notifyListeners();
  }
}
