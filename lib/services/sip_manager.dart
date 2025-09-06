// import 'package:sip_ua/sip_ua.dart';
//
// class SipManager implements SipUaHelperListener {
//   static final SipManager _instance = SipManager._internal();
//   late SIPUAHelper _helper;
//   bool _isRegistered = false;
//   bool _isCalling = false;
//
//   // Private constructor
//   SipManager._internal() {
//     _helper = SIPUAHelper();
//     _helper.addListener(this);
//   }
//
//   // Singleton instance
//   factory SipManager() => _instance;
//
//   // Register SIP
//   void registerSip(Map<String, dynamic> user) {
//     final settings = UaSettings(
//       webSocketUrl: 'wss://${user['domain']}', // Replace with your SIP server's WebSocket URL
//       sipUri: user['sipUri'],
//       displayName: user['username'],
//       authorizationUser: user['username'],
//       password: user['password'],
//     );
//
//     _helper.start(settings);
//   }
//
//   // Make a call
//   void makeCall(String number) {
//     _helper.call(number);
//     _isCalling = true;
//   }
//
//   // End the current call
//   void endCall() {
//     _helper.hangup();
//     _isCalling = false;
//   }
//
//   // Getters
//   bool get isRegistered => _isRegistered;
//   bool get isCalling => _isCalling;
//
//   // SIP UA Listener Methods
//   @override
//   void registrationStateChanged(RegistrationState state) {
//     _isRegistered = state.state == RegistrationStateEnum.REGISTERED;
//   }
//
//   @override
//   void callStateChanged(Call call, CallState state) {
//     _isCalling = state.state != CallStateEnum.CALL_ENDED;
//   }
//
//   @override
//   void transportStateChanged(TransportState state) {}
//
//   @override
//   void onNewMessage(SIPMessageRequest msg) {}
// }