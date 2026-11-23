import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'dart:async';

import 'config/app_config.dart';
import 'models/app_appearance.dart';
import 'repositories/product_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/firestore_settings_repository.dart';
import 'config/remote_data_config.dart';
import 'services/auth_service.dart';
import 'views/auth_gate.dart';
import 'views/home_screen.dart';
import 'views/forgot_password_screen.dart';
import 'views/login_screen.dart';
import 'views/register_screen.dart';
import 'views/user_inventory.dart';

export 'views/home_screen.dart';
export 'views/login_screen.dart';
export 'views/dashboard_screen.dart';
export 'views/products_screen.dart';

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.repository,
    this.authService,
    this.settingsRepository,
  });

  final ProductRepository? repository;
  final AuthService? authService;
  final SettingsRepository? settingsRepository;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthService _auth;
  late final SettingsRepository _settings;
  AppAppearance _appearance = const AppAppearance();
  StreamSubscription<bool>? _authChanges;

  @override
  void initState() {
    super.initState();
    _auth = widget.authService ?? FirebaseAuthService();
    _settings =
        widget.settingsRepository ??
        (remoteDataEnabled && widget.authService == null
            ? FirestoreSettingsRepository(
                FirebaseFirestore.instance,
                FirebaseAuth.instance,
              )
            : FileSettingsRepository());
    _authChanges = _auth.authStateChanges.listen((_) => _loadAppearance());
    if (widget.authService == null || widget.settingsRepository != null) {
      _loadAppearance();
    }
  }

  @override
  void dispose() {
    _authChanges?.cancel();
    super.dispose();
  }

  Future<void> _loadAppearance() async {
    try {
      final saved = await _settings.loadAppearance();
      if (mounted) {
        setState(() => _appearance = saved);
      }
    } catch (_) {
      // La app sigue disponible con el tema e idioma predeterminados.
    }
  }

  Future<void> _changeAppearance(AppAppearance appearance) async {
    await _settings.saveAppearance(appearance);
    if (mounted) {
      setState(() => _appearance = appearance);
    }
  }

  @override
  Widget build(BuildContext context) {
    final light = ThemeData(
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
    );
    return MaterialApp(
      title: 'Stockly',
      debugShowCheckedModeBanner: false,
      theme: light,
      darkTheme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: const Color(0xFF142522),
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: _appearance.themeMode,
      locale: Locale(_appearance.languageCode),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('es'), Locale('en')],
      routes: {
        '/': (_) => const HomeScreen(),
        '/login': (_) => LoginScreen(authService: _auth),
        '/register': (_) => RegisterScreen(authService: _auth),
        '/forgot-password': (_) => ForgotPasswordScreen(authService: _auth),
        '/dashboard': (_) => _protected(dashboard: true),
        '/products': (_) => _protected(),
        '/sales': (_) => _protected(sales: true),
        '/settings': (_) => _protected(settings: true),
      },
    );
  }

  Widget _protected({
    bool dashboard = false,
    bool sales = false,
    bool settings = false,
  }) => AuthGate(
    authService: _auth,
    child: UserInventory(
      auth: _auth,
      repository: widget.repository,
      dashboard: dashboard,
      sales: sales,
      settingsPage: settings,
      settingsRepository: _settings,
      appearance: _appearance,
      onAppearanceChanged: _changeAppearance,
    ),
  );
}
