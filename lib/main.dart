import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'stockly_app.dart';

export 'stockly_app.dart' show MyApp;

Future<void> main() async {
  // Inicializar Flutter.
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Iniciar Stockly.
  runApp(const MyApp());
}
