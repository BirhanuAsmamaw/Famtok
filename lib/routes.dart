import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/otp_verification_screen.dart';
import 'screens/home_screen.dart';
import 'screens/name_email_screen.dart';
import 'screens/topup_screen.dart';
import 'screens/calling_screen.dart';
import 'screens/add_contacts_screen.dart';
import 'screens/contact_list_screen.dart';
import 'screens/calls_info.dart';
import 'screens/contact_us.dart';
import 'screens/give_feedback.dart';
import 'screens/about.dart';
import 'screens/notification_settings.dart';
import 'screens/security_settings.dart';
import 'screens/profile_settings.dart';
import 'screens/recharge_screen.dart';
// import 'screens/configure_account_screen.dart';

class AppRoutes {
  static const login = '/login';
  static const otpVerification = '/otp-verification';
  static const nameEmail = '/name-email';
  static const home = '/home';
  static const callsInfo = '/calls-info';
  static const contactUs = '/contact-us';
  static const feedbacks = '/feedbacks';
  static const profileSettings = '/profile-settings';
  static const securitySettings = '/security-settings';
  static const notificationSettings = '/notification-settings';
  static const about = '/about';
  static const topup = '/topup';
  static const addContact = '/add-contact';
  static const contacts = '/contacts';
  static const calling = '/calling';
  static const recharge = '/recharge';
  // static const configureAccount = '/configure-account';
}

final appRoutes = <String, Widget Function(BuildContext)>{
  AppRoutes.login: (context) => const LoginScreen(),
  AppRoutes.otpVerification: (context) => const OTPVerificationScreen(),
  AppRoutes.nameEmail: (context) => const NameEmailScreen(),
  AppRoutes.home: (context) => const HomeScreen(),
  // AppRoutes.configureAccount: (context) => const ConfigureAccountScreen(),
  AppRoutes.callsInfo: (context) => const InternationalCallsScreen(),
  AppRoutes.contactUs: (context) => const ContactUsScreen(),
  AppRoutes.feedbacks: (context) => const GiveFeedbackScreen(),
  AppRoutes.profileSettings: (context) => const ProfileSettingsScreen(),
  AppRoutes.securitySettings: (context) => const SecuritySettingsScreen(),
  AppRoutes.notificationSettings: (context) =>
      const NotificationSettingsScreen(),
  AppRoutes.about: (context) => const AboutScreen(),
  AppRoutes.topup: (context) => const TopupScreen(),
  AppRoutes.addContact: (context) => const AddContactScreen(),
  AppRoutes.contacts: (context) => const ContactListScreen(),
  AppRoutes.recharge: (context) => const RechargeScreen(),
  AppRoutes.calling: (context) => CallingScreen(
        displayName: ModalRoute.of(context)!.settings.arguments as String,
        phoneNumber: ModalRoute.of(context)!.settings.arguments as String,
      ),
};
