import 'package:flutter/material.dart';

import '../config/app_config.dart';
import 'shared.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: PageBody(
      children: [
        text('Stockly', size: 22, weight: FontWeight.w700),
        SizedBox(height: MediaQuery.sizeOf(context).height < 700 ? 24 : 64),
        const StocklyMark(size: 96, alignment: Alignment.center),
        const SizedBox(height: 8),
        text('Bienvenido a\nStockly', size: 32, weight: FontWeight.w700),
        text('Tu inventario, siempre organizado.', size: 16, color: muted),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => Navigator.pushNamed(context, '/login'),
          child: const Text('Ingresar'),
        ),
        text(
          'Organiza productos, consulta existencias\ny lleva el control de tu negocio.',
          color: muted,
        ),
        const SizedBox(height: 48),
        text(
          'SIMPLE. CLARO. SIEMPRE A MANO.',
          size: 11,
          weight: FontWeight.w600,
          color: primary,
        ),
      ],
    ),
  );
}
