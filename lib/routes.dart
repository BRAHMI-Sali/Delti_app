import 'package:flutter/material.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/verification_screen.dart';
import '../../features/client/presentation/screens/account_settings_screen.dart';
import '../../features/client/presentation/screens/alert_screen.dart';
import '../../features/client/presentation/screens/client_profile_screen.dart';
import '../../features/client/presentation/screens/history_screen.dart';
import '../../features/client/presentation/screens/home_screen.dart';
import '../../features/client/presentation/screens/my_tickets_screen.dart';
import '../../features/client/presentation/screens/scan_ticket_screen.dart';
import '../../features/client/presentation/screens/service_screen.dart';
import '../../features/client/presentation/screens/ticket_screen.dart';
import '../../features/provider/presentation/screens/provider_account_settings_screen.dart';
import '../../features/provider/presentation/screens/provider_main_screen.dart';
import 'core/screens/privacy_terms_screen.dart';

class AppRoutes {
  // --- Auth Routes ---
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/signup';
  static const String verify = '/verify';

  // --- Shared Routes (Core) ---
  static const String privacyTerms = '/privacy-terms';

  // --- Client Routes ---
  static const String clientHome = '/home';
  static const String clientHistory = '/client/history';
  static const String clientProfile = '/profile';
  static const String clientSettings = '/account-settings';
  static const String notifications = '/notifications';
  static const String myTickets = '/my-tickets';
  static const String ticketDetails = '/ticket-details';
  static const String scanTicket = '/scan-ticket';
  static const String serviceDetails = '/service';

  // --- Provider Routes ---
  static const String providerHome = '/provider';
  static const String providerSettings = '/provider/settings';
}

final Map<String, WidgetBuilder> appRoutes = {
  // --- Splash & Auth ---
  AppRoutes.splash: (context) => const DeltiSplashScreen(),
  'Login': (context) => const LoginScreen(),
  AppRoutes.login: (context) => const LoginScreen(),
  'SignUp': (context) => const SignUpScreen(),
  AppRoutes.register: (context) => const SignUpScreen(),
  '/register': (context) => const SignUpScreen(),
  'Verify': (context) => const VerificationScreen(),
  AppRoutes.verify: (context) => const VerificationScreen(),

  // --- Shared ---
  'Privacy': (context) {
    final bool isProvider =
        (ModalRoute.of(context)?.settings.arguments as bool?) ?? false;
    return PrivacyTermsScreen(isProvider: isProvider);
  },
  AppRoutes.privacyTerms: (context) {
    final bool isProvider =
        (ModalRoute.of(context)?.settings.arguments as bool?) ?? false;
    return PrivacyTermsScreen(isProvider: isProvider);
  },

  // --- Client ---
  'ClientHome': (context) => const HomeScreen(),
  AppRoutes.clientHome: (context) => const HomeScreen(),
  '/client': (context) => const HomeScreen(),
  'History': (context) => const HistoryScreen(),
  AppRoutes.clientHistory: (context) => const HistoryScreen(),
  'Profile': (context) => const ClientProfile(),
  AppRoutes.clientProfile: (context) => const ClientProfile(),
  'AccountSettings': (context) => const AccountSettingsScreen(),
  AppRoutes.clientSettings: (context) => const AccountSettingsScreen(),
  'Notifications': (context) => const AlertScreen(),
  AppRoutes.notifications: (context) => const AlertScreen(),
  'MyTickets': (context) => const MyTicketsScreen(),
  AppRoutes.myTickets: (context) => const MyTicketsScreen(),
  'TicketDetails': (context) => const TicketScreen(),
  AppRoutes.ticketDetails: (context) => const TicketScreen(),
  'ScanTicket': (context) => const ScanTicketScreen(),
  AppRoutes.scanTicket: (context) => const ScanTicketScreen(),
  'ServiceDetails': (context) => const ServiceScreen(),
  AppRoutes.serviceDetails: (context) => const ServiceScreen(),

  // --- Provider ---
  'ProviderHome': (context) => const ProviderMainScreen(),
  AppRoutes.providerHome: (context) => const ProviderMainScreen(),
  'ProviderSettings': (context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    return ProviderAccountSettingsScreen(
      service: args?['service'] ?? <String, dynamic>{},
      provider: args?['provider'] ?? <String, dynamic>{},
      onSaved: args?['onSaved'] ?? () {},
    );
  },
  AppRoutes.providerSettings: (context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    return ProviderAccountSettingsScreen(
      service: args?['service'] ?? <String, dynamic>{},
      provider: args?['provider'] ?? <String, dynamic>{},
      onSaved: args?['onSaved'] ?? () {},
    );
  },
};