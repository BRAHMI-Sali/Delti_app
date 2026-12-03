import 'package:flutter/material.dart';

import 'core/widgets/privacy_terms.dart';
import 'features/authentification/screens/signup_screen.dart';
import 'features/authentification/screens/splash_screen.dart';
import 'features/authentification/screens/verification_screen.dart';
import 'features/client/screens/account_settings_screen.dart';
import 'features/client/screens/alert_screen.dart';
import 'features/client/screens/client_profile_screen.dart';
import 'features/client/screens/history_screen.dart';
import 'features/client/screens/home_screen.dart';
import 'features/client/screens/login_screen.dart';
import 'features/client/screens/my_tickets_screen.dart';
import 'features/client/screens/scan_ticket_screen.dart';
import 'features/client/screens/service_screen.dart';
import 'features/client/screens/ticket_screen.dart';
import 'features/provider/screens/provider_main_screen.dart';

final Map<String, WidgetBuilder> appRoutes = {
  '/': (context) => const DeltiSplashScreen(nextScreen: LoginScreen()),
  'Login': (context) => const LoginScreen(),
  '/login': (context) => const LoginScreen(),
  'SignUp': (context) => const SignUpScreen(),
  '/signup': (context) => const SignUpScreen(),
  'Verify': (context) => const VerificationScreen(),
  '/verify': (context) => const VerificationScreen(),
  'ClientHome': (context) => const HomeScreen(),
  '/home': (context) => const HomeScreen(),
  'ProviderHome': (context) => const ProviderMainScreen(),
  '/provider': (context) => const ProviderMainScreen(),
  'ServiceDetails': (context) => const ServiceScreen(),
  '/service': (context) => const ServiceScreen(),
  'Profile': (context) => const ClientProfile(),
  'AccountSettings': (context) => const AccountSettingsScreen(),
  'Notifications': (context) => const AlertScreen(),
  'History': (context) => const HistoryScreen(),
  'Privacy': (context) => const PrivacyTermsScreen(),
  'MyTickets': (context) => const MyTicketsScreen(),
  'TicketDetails': (context) => const TicketScreen(),
  'ScanTicket': (context) => const ScanTicketScreen(),
};
