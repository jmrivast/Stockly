import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'data/user_repository.dart';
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
          child: _UserInventory(
            auth: auth,
            repository: repository,
            dashboard: true,
          ),
        ),
        '/products': (_) => AuthGate(
          authService: auth,
          child: _UserInventory(
            auth: auth,
            repository: repository,
            dashboard: false,
          ),
        ),
      },
    );
  }
}

/// Resuelve el repositorio después de comprobar la sesión activa.
class _UserInventory extends StatefulWidget {
  const _UserInventory({
    required this.auth,
    required this.repository,
    required this.dashboard,
  });
  final AuthService auth;
  final ProductRepository? repository;
  final bool dashboard;
  @override
  State<_UserInventory> createState() => _UserInventoryState();
}

class _UserInventoryState extends State<_UserInventory> {
  String? _uid;
  Future<ProductRepository>? _loading;

  @override
  Widget build(BuildContext context) {
    final uid = widget.auth.userId;
    if (uid == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_uid != uid) {
      _uid = uid;
      _loading = widget.repository == null
          ? repositoryForUser(uid)
          : Future.value(widget.repository!);
    }
    return FutureBuilder<ProductRepository>(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () =>
                    setState(() => _loading = repositoryForUser(uid)),
                child: const Text('No se pudo abrir el inventario. Reintentar'),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return widget.dashboard
            ? DashboardScreen(
                repository: snapshot.data!,
                authService: widget.auth,
              )
            : ProductsScreen(repository: snapshot.data!);
      },
    );
  }
}
