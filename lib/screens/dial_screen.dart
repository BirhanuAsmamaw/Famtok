import 'dart:convert';

import 'package:famtok/screens/calling_screen.dart';
import 'package:flutter/material.dart';
import 'package:famtok/app_theme.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:siprix_voip_sdk/accounts_model.dart';
import 'package:siprix_voip_sdk/calls_model.dart';

class DialScreen extends StatefulWidget {
  final Function(String) onNumberUpdate;

  const DialScreen({super.key, required this.onNumberUpdate});

  @override
  _DialScreenState createState() => _DialScreenState();
}

class _DialScreenState extends State<DialScreen> {
  String _dialedNumber = '';
  final loadingDialog = LoadingDialog();

  @override
  void initState() {
    super.initState();
    _addAccount();
  }

  Future<void> _addAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (userJson == null) {
      showSnackBar("No registered user found.");
      return;
    }

    final user = jsonDecode(userJson);
    final username = user['morUser']['username'];
    final pass = user['morUser']['password'];
    if (username == null || pass == null) {
      showSnackBar("No username or password found.");
      return;
    }

    AccountModel account = AccountModel();
    account.sipServer = "147.93.43.57";
    account.sipExtension = username;
    account.sipPassword = pass;
    account.expireTime = 300;
    context.read<AccountsModel>().addAccount(account).catchError(showSnackBar);
  }

  void showSnackBar(dynamic err) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
  }

  void _makeCall() {
    if (_dialedNumber.isNotEmpty) {
      final accounts = context.read<AccountsModel>();
      if (accounts.selAccountId == null) return;

      CallDestination dest =
          CallDestination(_dialedNumber, accounts.selAccountId!, false);

      context.read<CallsModel>().invite(dest).catchError(showSnackBar);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CallingScreen(
            displayName: _dialedNumber,
            phoneNumber: _dialedNumber,
          ),
        ),
      );
    } else {
      showSnackBar("No number dialed.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildNumberDisplay(),
        Expanded(child: _buildDialPad()),
        _buildCallButton(),
      ],
    );
  }

  Widget _buildNumberDisplay() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            readOnly: true,
            controller: TextEditingController(text: _dialedNumber),
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: 'Enter number',
              suffixIcon: _dialedNumber.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.backspace),
                      onPressed: _deleteLastDigit,
                    )
                  : null,
            ),
            textAlign: TextAlign.center,
          ),
          Divider(color: AppTheme.primaryMaroon),
        ],
      ),
    );
  }

  Widget _buildDialPad() {
    return Container(
      padding: EdgeInsets.all(20),
      child: GridView.count(
        crossAxisCount: 3,
        childAspectRatio: 1.3,
        physics: NeverScrollableScrollPhysics(),
        children: [
          _DialButton(number: '1', letters: '', onPressed: _addDigit),
          _DialButton(number: '2', letters: 'ABC', onPressed: _addDigit),
          _DialButton(number: '3', letters: 'DEF', onPressed: _addDigit),
          _DialButton(number: '4', letters: 'GHI', onPressed: _addDigit),
          _DialButton(number: '5', letters: 'JKL', onPressed: _addDigit),
          _DialButton(number: '6', letters: 'MNO', onPressed: _addDigit),
          _DialButton(number: '7', letters: 'PQRS', onPressed: _addDigit),
          _DialButton(number: '8', letters: 'TUV', onPressed: _addDigit),
          _DialButton(number: '9', letters: 'WXYZ', onPressed: _addDigit),
          _DialButton(number: '*', letters: '', onPressed: _addDigit),
          _DialButton(number: '0', letters: '+', onPressed: _addDigit),
          _DialButton(number: '#', letters: '', onPressed: _addDigit),
        ],
      ),
    );
  }

  Widget _buildCallButton() {
    return FloatingActionButton(
      backgroundColor: AppTheme.primaryMaroon,
      onPressed: _dialedNumber.isNotEmpty ? _makeCall : null,
      child: Icon(Iconsax.call, color: Colors.white),
    );
  }

  void _addDigit(String number) {
    setState(() {
      _dialedNumber += number;
      widget.onNumberUpdate(_dialedNumber);
    });
  }

  void _deleteLastDigit() {
    if (_dialedNumber.isNotEmpty) {
      setState(() {
        _dialedNumber = _dialedNumber.substring(0, _dialedNumber.length - 1);
        widget.onNumberUpdate(_dialedNumber);
      });
    }
  }
}

class _DialButton extends StatelessWidget {
  final String number;
  final String letters;
  final Function(String) onPressed;

  const _DialButton({
    required this.number,
    required this.letters,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(50),
        onTap: () => onPressed(number),
        onLongPress: () {
          if (number == '0') {
            onPressed('+');
          }
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              number,
              style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryMaroon),
            ),
            Text(
              letters,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class LoadingDialog {
  AlertDialog? dialog;

  show(BuildContext c) {
    debugPrint("LoadingDialog show");
    dialog = const AlertDialog(title: Text("Loading..."));
    return showDialog(
        context: c,
        barrierDismissible: false,
        builder: (BuildContext c) {
          return dialog!;
        });
  }

  hide(BuildContext c) {
    if (dialog != null) {
      Navigator.pop(c);
      dialog = null;
    }
  }
}
