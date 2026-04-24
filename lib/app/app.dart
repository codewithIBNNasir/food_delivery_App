import 'package:dinedrop/app/app_router.dart';
import 'package:dinedrop/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked_services/stacked_services.dart';

class DineDropApp extends StatelessWidget {
  const DineDropApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dine&Drop',
      debugShowCheckedModeBanner: false,
      navigatorKey: StackedService.navigatorKey,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      onGenerateRoute: AppRouter.onGenerateRoute,
      initialRoute: AppRoutes.startup,
    );
  }
}
