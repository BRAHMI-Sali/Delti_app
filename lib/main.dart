import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'routes.dart';
import 'core/config/app_config.dart';
import 'core/database/session_storage.dart';
import 'core/database/sqlite_local_store.dart';
import 'core/network/dio_api_gateway.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/logic/auth_cubit.dart';
import 'features/client/data/repositories/service_repository.dart';
import 'features/client/data/repositories/ticket_repository.dart';
import 'features/client/logic/service_cubit.dart';
import 'features/client/logic/ticket_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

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
  );

  runApp(
    DeltiApp(
      authRepository: authRepository,
      serviceRepository: serviceRepository,
      ticketRepository: ticketRepository,
      localStore: localStore,
      apiGateway: apiGateway,
    ),
  );
}

class DeltiApp extends StatelessWidget {
  const DeltiApp({
    super.key,
    required this.authRepository,
    required this.serviceRepository,
    required this.ticketRepository,
    required this.localStore,
    required this.apiGateway,
  });

  final AuthRepository authRepository;
  final ServiceRepository serviceRepository;
  final TicketRepository ticketRepository;
  final SqliteLocalStore localStore;
  final DioApiGateway apiGateway;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) =>
              AuthCubit(authRepository: authRepository)..checkSession(),
        ),
        BlocProvider<ServiceCubit>(
          create: (_) => ServiceCubit(serviceRepository)..loadServices(),
        ),
        BlocProvider<TicketCubit>(
          create: (_) => TicketCubit(ticketRepository)..loadTickets(),
        ),
      ],
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: AppColors.scaffoldBackground,
          primaryColor: AppColors.primaryColor,
          useMaterial3: true,
        ),
        initialRoute: AppRoutes.splash,
        routes: appRoutes,
      ),
    );
  }
}