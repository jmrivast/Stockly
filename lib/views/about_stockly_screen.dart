import 'package:flutter/material.dart';

class AboutStocklyScreen extends StatelessWidget {
  const AboutStocklyScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Acerca de Stockly')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Icon(
          Icons.inventory_2_outlined,
          size: 72,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Stockly',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ),
        Center(child: Text('Tu inventario, siempre organizado')),
        SizedBox(height: 28),
        Text(
          'Acerca de la aplicación',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 8),
        Text(
          'Stockly ayuda a gestionar productos, categorías, existencias '
          'y ventas desde el teléfono.',
        ),
        SizedBox(height: 16),
        ListTile(
          leading: Icon(Icons.school_outlined),
          title: Text('Proyecto académico'),
          subtitle: Text('Desarrollo de Aplicaciones Móviles · PUCMM'),
        ),
        ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('Versión'),
          subtitle: Text('En desarrollo'),
        ),
        ListTile(
          leading: Icon(Icons.security_outlined),
          title: Text('Privacidad'),
          subtitle: Text(
            'Los datos del perfil y las fotos están guardados '
            'localmente en este dispositivo.',
          ),
        ),
      ],
    ),
  );
}
