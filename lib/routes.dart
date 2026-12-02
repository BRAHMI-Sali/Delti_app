import 'package:flutter/material.dart';

import 'core/screens/privacy_terms_screen.dart';
import 'features/authentification/screens/splash_screen.dart';

// Sally's screens
import 'features/client/screens/account_settings_screen.dart';
import 'features/client/screens/alert_screen.dart';
import 'features/client/screens/client_profile_screen.dart';
import 'features/client/screens/history_screen.dart';
import 'features/client/screens/my_tickets_screen.dart';
import 'features/client/screens/scan_ticket_screen.dart';
import 'features/client/screens/ticket_screen.dart';
import 'features/client/screens/home_screen.dart';


final Map<String, WidgetBuilder> appRoutes = {
  '/': (context) => const DeltiSplashScreen(
    nextScreen: ClientProfile(), // Soundous replace with LoginScreen
  ),
  // 'Login': (context) => const LoginScreen(),
   'ClientHome': (context) =>  HomeScreen(),
  'Profile': (context) => const ClientProfile(),
  'AccountSettings': (context) => const AccountSettingsScreen(),
  'Notifications': (context) => const AlertScreen(),
  'History': (context) => const HistoryScreen(),
  'Privacy': (context) => const ProviderPrivacyTermsScreen(),
  'MyTickets': (context) => const MyTicketsScreen(),
  'TicketDetails': (context) => const TicketScreen(),
  'ScanTicket': (context) => const ScanTicketScreen(),
  
};
