import 'package:flutter/material.dart';

Widget text(
  String s, {
  double size = 14,
  FontWeight weight = FontWeight.w400,
  Color? color,
  TextAlign align = TextAlign.center,
}) => Builder(
  builder: (context) => Text(
    s,
    textAlign: align,
    style: TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      height: 1.4,
    ),
  ),
);

class PageBody extends StatelessWidget {
  final List<Widget> children;
  final double maxWidth;
  const PageBody({super.key, required this.children, this.maxWidth = 438});
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: 16),
                children[i],
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class StocklyMark extends StatelessWidget {
  final double size;
  final Alignment alignment;
  const StocklyMark({
    super.key,
    this.size = 64,
    this.alignment = Alignment.centerLeft,
  });
  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _MarkPainter(Theme.of(context).colorScheme.primary),
      ),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64, size.height / 64);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(10, 20, 44, 36),
        const Radius.circular(4),
      ),
      p,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(6, 10, 52, 12),
        const Radius.circular(3),
      ),
      p,
    );
    canvas.drawLine(const Offset(26, 35), const Offset(38, 35), p);
  }

  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

class StockCard extends StatelessWidget {
  final List<Widget> children;
  final Color? color;
  const StockCard({super.key, required this.children, this.color});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: color ?? Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 4),
          children[i],
        ],
      ],
    ),
  );
}

class StockNavigation extends StatelessWidget {
  final int selected;
  const StockNavigation({super.key, required this.selected});
  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: selected,
    backgroundColor: Theme.of(context).colorScheme.surface,
    indicatorColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    onDestinationSelected: (i) {
      if (i != selected) {
        Navigator.pushReplacementNamed(
          context,
          ['/dashboard', '/products', '/sales'][i],
        );
      }
    },
    destinations: const [
      NavigationDestination(
        icon: Icon(Icons.space_dashboard_outlined),
        label: 'Panel',
      ),
      NavigationDestination(
        icon: Icon(Icons.inventory_2_outlined),
        label: 'Productos',
      ),
      NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        label: 'Ventas',
      ),
    ],
  );
}
