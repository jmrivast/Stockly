import 'repositories/product_repository.dart';
import 'data/app_repository.dart';

import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'views/home_screen.dart';
import 'views/login_screen.dart';
import 'views/dashboard_screen.dart';
import 'views/products_screen.dart';
export 'views/home_screen.dart';
export 'views/login_screen.dart';
export 'views/dashboard_screen.dart';
export 'views/products_screen.dart';
export 'models/demo_product.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.repository});
  final ProductRepository? repository;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Stockly',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        surface: background,
      ),
      textTheme: ThemeData.light().textTheme.apply(
        fontFamily: 'Inter',
        bodyColor: dark,
        displayColor: dark,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD5E4DC)),
        ),
      ),
    ),
    routes: {
      '/': (_) => const HomeScreen(),
      '/login': (_) => const LoginScreen(),
      '/dashboard': (_) =>
          DashboardScreen(repository: repository ?? appProductRepository),
      '/products': (_) =>
          ProductsScreen(repository: repository ?? appProductRepository),
    },
  );
}
