import 'package:flutter/material.dart';

import 'core/theme/app_colors.dart';
import 'routes.dart';

void main() {
  runApp(const DeltiApp());
}

class DeltiApp extends StatelessWidget {
  const DeltiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
    );
  }
}
