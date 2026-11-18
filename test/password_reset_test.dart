import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockly_v2/stockly_app.dart';

import 'test_auth_service.dart';
import 'test_repository.dart';

void main() {
  testWidgets('Recuperación valida correo y solicita enlace', (tester) async {
    final auth = TestAuthService();
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      MyApp(repository: await demoRepository(), authService: auth),
    );

    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('¿Olvidaste tu contraseña?'));
    await tester.tap(find.text('¿Olvidaste tu contraseña?'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Enviar enlace'));
    await tester.tap(find.text('Enviar enlace'));
    await tester.pumpAndSettle();
    expect(find.text('Introduce un correo válido.'), findsOneWidget);
    expect(auth.lastResetEmail, isNull);

    await tester.enterText(
      find.byKey(const Key('reset-email')),
      'cliente@stockly.com',
    );
    await tester.ensureVisible(find.text('Enviar enlace'));
    await tester.tap(find.text('Enviar enlace'));
    await tester.pumpAndSettle();

    expect(auth.lastResetEmail, 'cliente@stockly.com');
    expect(find.textContaining('Si existe una cuenta'), findsOneWidget);
    expect(auth.isSignedIn, isFalse);
    await tester.ensureVisible(find.text('Volver al inicio de sesión'));
    await tester.tap(find.text('Volver al inicio de sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Acceso al sistema'), findsOneWidget);
  });
}
