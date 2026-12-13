import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'routes.dart';
import 'core/config/app_config.dart';
import 'core/database/session_storage.dart';
import 'core/database/sqlite_local_store.dart';
import 'core/network/dio_api_gateway.dart';
import 'core/services/fcm_service.dart';
import 'core/theme/app_colors.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/logic/auth_cubit.dart';
import 'features/client/data/repositories/notification_repository.dart';
import 'features/client/data/repositories/service_repository.dart';
import 'features/client/data/repositories/ticket_repository.dart';
import 'features/client/logic/notification_cubit.dart';
import 'features/client/logic/service_cubit.dart';
import 'features/client/logic/ticket_cubit.dart';
import 'features/provider/data/repositories/provider_repository.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'l10n/local_cubit.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase before using any Firebase service (FCM).
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Register background FCM handler before runApp.
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final sessionStorage = SessionStorage();
  final localStore = SqliteLocalStore();
  final apiGateway = DioApiGateway(sessionStorage);

  final authRepository = AuthRepository(
    apiGateway: apiGateway,
    sessionStorage: sessionStorage,
  );
  final serviceRepository = ServiceRepository(
    apiGateway: apiGateway,
    localStore: localStore,
  );
  final ticketRepository = TicketRepository(
    apiGateway: apiGateway,
    localStore: localStore,
  );
  final providerRepository = ProviderRepository(
    apiGateway: apiGateway,
    sessionStorage: sessionStorage,
    localStore: localStore,
  );
  final notificationRepository = NotificationRepository(localStore);
  final notificationCubit = NotificationCubit(notificationRepository);

  void handleNotificationTap(RemoteMessage message) {
    // Save tap-opened notification if it wasn't already captured.
    unawaited(
      notificationCubit.addFromMessage(
        id: message.messageId ??
            (message.data['id']?.toString() ??
                'tap_${DateTime.now().millisecondsSinceEpoch}'),
        title: message.notification?.title ??
            (message.data['title']?.toString() ?? 'Delti'),
        body: message.notification?.body ??
            (message.data['body']?.toString() ?? 'You have a new alert.'),
        data: message.data.map((k, v) => MapEntry(k.toString(), v.toString())),
      ),
    );
    void go() => navigatorKey.currentState?.pushNamed(AppRoutes.notifications);
    if (navigatorKey.currentState != null) {
      go();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => go());
    }
  }

  final fcmService = FcmService(
    onMessageReceived: (message) async {
      await notificationCubit.addFromMessage(
        id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: message.notification?.title ??
            (message.data['title']?.toString() ?? 'Delti'),
        body: message.notification?.body ??
            (message.data['body']?.toString() ?? 'You have a new alert.'),
        data: message.data.map((k, v) => MapEntry(k.toString(), v.toString())),
      );
    },
    onNotificationTap: handleNotificationTap,
  );
  await fcmService.initialize();

  runApp(
    DeltiApp(
      authRepository: authRepository,
      serviceRepository: serviceRepository,
      ticketRepository: ticketRepository,
      providerRepository: providerRepository,
      localStore: localStore,
      apiGateway: apiGateway,
      notificationCubit: notificationCubit,
    ),
  );
}

class DeltiApp extends StatelessWidget {
  const DeltiApp({
    super.key,
    required this.authRepository,
    required this.serviceRepository,
    required this.ticketRepository,
    required this.providerRepository,
    required this.localStore,
    required this.apiGateway,
    required this.notificationCubit,
  });

  final AuthRepository authRepository;
  final ServiceRepository serviceRepository;
  final TicketRepository ticketRepository;
  final ProviderRepository providerRepository;
  final SqliteLocalStore localStore;
  final DioApiGateway apiGateway;
  final NotificationCubit notificationCubit;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ProviderRepository>.value(
      value: providerRepository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>(
            create: (_) => AuthCubit(
              authRepository: authRepository,
              localStore: localStore,
            )..checkSession(),
          ),
          BlocProvider<ServiceCubit>(
            create: (_) => ServiceCubit(serviceRepository)..loadServices(),
          ),
          BlocProvider<TicketCubit>(
            create: (_) => TicketCubit(ticketRepository)..loadTickets(),
          ),
          BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()..load()),
          BlocProvider<NotificationCubit>.value(value: notificationCubit),
        ],
        child: BlocBuilder<LocaleCubit, LocaleState>(
          builder: (context, localeState) {
            return MaterialApp(
              navigatorKey: navigatorKey,
              title: AppConfig.appName,
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                scaffoldBackgroundColor: AppColors.scaffoldBackground,
                primaryColor: AppColors.primaryColor,
                useMaterial3: true,
              ),
              locale: localeState.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              initialRoute: AppRoutes.splash,
              routes: appRoutes,
            );
          },
        ),
      ),
    );
  }
}

