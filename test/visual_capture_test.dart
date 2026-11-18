import 'test_repository.dart';
import 'test_auth_service.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockly_v2/stockly_app.dart';

void main() {
  testWidgets('Capturas de las cuatro pantallas implementadas', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final font = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await font.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
    final key = GlobalKey();
    final auth = TestAuthService();
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MyApp(repository: await demoRepository(), authService: auth),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> save(String name) async {
      await tester.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('build/evidencias/$name.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
      expect(tester.takeException(), isNull);
    }

    await save('01_inicio');
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();
    await save('02_acceso');
    await tester.enterText(find.byKey(const Key('email')), 'demo@stockly.com');
    await tester.enterText(find.byKey(const Key('password')), 'ejemplo');
    await tester.ensureVisible(find.text('Iniciar sesión'));
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    await save('03_panel');
    await tester.ensureVisible(find.text('Gestionar productos'));
    await tester.tap(find.text('Gestionar productos'));
    await tester.pumpAndSettle();
    await save('04_productos');
  });
}
