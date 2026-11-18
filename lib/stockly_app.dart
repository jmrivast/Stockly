import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'data/app_repository.dart';
import 'repositories/product_repository.dart';
import 'services/auth_service.dart';
import 'views/auth_gate.dart';
import 'views/dashboard_screen.dart';
import 'views/home_screen.dart';
import 'views/forgot_password_screen.dart';
import 'views/login_screen.dart';
import 'views/products_screen.dart';
import 'views/register_screen.dart';

export 'views/home_screen.dart';
export 'views/login_screen.dart';
export 'views/dashboard_screen.dart';
export 'views/products_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.repository, this.authService});

  final ProductRepository? repository;
  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    final auth = authService ?? FirebaseAuthService();
    final products = repository ?? appProductRepository;

    return MaterialApp(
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
        '/login': (_) => LoginScreen(authService: auth),
        '/register': (_) => RegisterScreen(authService: auth),
        '/forgot-password': (_) => ForgotPasswordScreen(authService: auth),
        '/dashboard': (_) => AuthGate(
          authService: auth,
          child: DashboardScreen(repository: products, authService: auth),
        ),
        '/products': (_) => AuthGate(
          authService: auth,
          child: ProductsScreen(repository: products),
        ),
      },
    );
  }
}
