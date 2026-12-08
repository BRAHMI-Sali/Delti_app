import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/database/sqlite_local_store.dart';
import 'core/network/dio_api_gateway.dart';
import 'core/theme/app_colors.dart';
import 'features/client/data/repositories/service_repository.dart';
import 'features/client/data/repositories/ticket_repository.dart';
import 'features/client/logic/service_cubit.dart';
import 'features/client/logic/ticket_cubit.dart';
import 'routes.dart';

void main() {
  runApp(const DeltiApp());
}

class DeltiApp extends StatelessWidget {
  const DeltiApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Shared cubits so every route sees the same data.
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ServiceCubit(
            ServiceRepository(
              apiGateway: DioApiGateway(),
              localStore: SqliteLocalStore(),
            ),
          )..loadServices(),
        ),
        BlocProvider(
          create: (_) => TicketCubit(TicketRepository())..loadTickets(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Delti',
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.scaffoldBackground,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primaryColor,
            primary: AppColors.primaryColor,
            secondary: AppColors.secondaryColor,
            surface: AppColors.surfaceColor,
          ),
          textTheme: const TextTheme(
            bodyMedium: TextStyle(color: AppColors.textPrimaryColor),
          ),
        ),
        initialRoute: '/',
        routes: appRoutes,
      ),
    );
  }
}
