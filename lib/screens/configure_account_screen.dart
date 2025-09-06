// import 'package:flutter/material.dart';
// import 'package:famtok/app_theme.dart';
// import 'package:famtok/services/sip_config.dart';
// import 'package:iconsax/iconsax.dart';
// import 'package:sip_ua/sip_ua.dart';

// class ConfigureAccountScreen extends StatefulWidget {
//   const ConfigureAccountScreen({super.key});

//   @override
//   State<ConfigureAccountScreen> createState() => _ConfigureAccountScreenState();
// }

// class _ConfigureAccountScreenState extends State<ConfigureAccountScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _usernameController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _serverIpController = TextEditingController();

//   late SipConfig sipConfig;

//   @override
//   void initState() {
//     super.initState();
//     sipConfig = SipConfig(); // Initialize SipConfig
//   }

//   @override
//   void dispose() {
//     _usernameController.dispose();
//     _passwordController.dispose();
//     _serverIpController.dispose();
//     super.dispose();
//   }

//   void _saveCredentials() {
//     if (_formKey.currentState!.validate()) {
//       final username = _usernameController.text;
//       final password = _passwordController.text;
//       final serverIp = _serverIpController.text;

//       // Create UaSettings with the provided credentials
//       final uaSettings = UaSettings()
//         ..uri = 'sip:$username@$serverIp'
//         ..password = password
//         ..webSocketUrl = 'wss://$serverIp'
//         ..authorizationUser = username
//         ..displayName = username;

//       // Start the SIP client with the new settings
//       sipConfig.initializeSip(uaSettings).then((_) {
//         Navigator.pop(context); // Go back to the previous screen
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Account configured successfully!')),
//         );
//       }).catchError((error) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to configure account: $error')),
//         );
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Configure SIP Account'),
//         backgroundColor: AppTheme.primaryMaroon,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               TextFormField(
//                 controller: _usernameController,
//                 decoration: InputDecoration(
//                   labelText: 'Username',
//                   prefixIcon: Icon(Icons.person, color: AppTheme.primaryMaroon),
//                 ),
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter your SIP username';
//                   }
//                   return null;
//                 },
//               ),
//               SizedBox(height: 20),
//               TextFormField(
//                 controller: _passwordController,
//                 obscureText: true,
//                 decoration: InputDecoration(
//                   labelText: 'Password',
//                   prefixIcon: Icon(Icons.lock, color: AppTheme.primaryMaroon),
//                 ),
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter your SIP password';
//                   }
//                   return null;
//                 },
//               ),
//               SizedBox(height: 20),
//               TextFormField(
//                 controller: _serverIpController,
//                 decoration: InputDecoration(
//                   labelText: 'Server IP',
//                   prefixIcon:
//                       Icon(Iconsax.computing, color: AppTheme.primaryMaroon),
//                 ),
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter your SIP server IP';
//                   }
//                   return null;
//                 },
//               ),
//               SizedBox(height: 30),
//               ElevatedButton(
//                 onPressed: _saveCredentials,
//                 style: ElevatedButton.styleFrom(
//                   iconColor: AppTheme.primaryMaroon,
//                   minimumSize: Size(double.infinity, 50),
//                 ),
//                 child: Text('Save Credentials'),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
