import 'package:flutter/material.dart';
import 'app_colors.dart';

class PtGridBackground extends StatelessWidget {
  final Widget child;
  const PtGridBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(painter: _GridPainter()),
        ),
        child,
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = PTColors.border.withValues(alpha: 0.22)
      ..strokeWidth = 0.7;

    const spacing = 25.0;

    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final markerPaint = Paint()
      ..color = PTColors.border.withValues(alpha: 0.5)
      ..strokeWidth = 1.2;

    for (double x = spacing * 2; x < size.width; x += spacing * 5) {
      for (double y = spacing * 2; y < size.height; y += spacing * 5) {
        canvas.drawCircle(Offset(x, y), 1.5, markerPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => false;
}

class PtFicharioCard extends StatelessWidget {
  final Widget child;
  final Color? corFundo;
  final Color corPino;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const PtFicharioCard({
    super.key,
    required this.child,
    this.corFundo,
    this.corPino = PTColors.primary,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = corFundo ?? Colors.white;
    const bordaEscura = Color(0xFF263F50);

    Widget card = Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: bordaEscura, width: 2),
        boxShadow: const [
          BoxShadow(
            color: PTColors.shadow,
            offset: Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Topo escuro
          Container(
            height: 36,
            decoration: const BoxDecoration(
              color: bordaEscura,
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 28,
                  right: 28,
                  child: Container(
                    height: 4,
                    decoration: const BoxDecoration(
                      color: Color(0xFFB43B50),
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(4)),
                    ),
                  ),
                ),
                Positioned(
                  left: 10, top: 9,
                  child: Container(
                    width: 7, height: 7,
                    decoration: BoxDecoration(
                      color: corPino, shape: BoxShape.circle,
                      border: Border.all(color: PTColors.white, width: 1),
                    ),
                  ),
                ),
                Positioned(
                  right: 10, top: 9,
                  child: Container(
                    width: 7, height: 7,
                    decoration: BoxDecoration(
                      color: corPino, shape: BoxShape.circle,
                      border: Border.all(color: PTColors.white, width: 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Conteúdo
          Padding(padding: padding, child: child),
        ],
      ),
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: onTap,
          child: card,
        ),
      );
    }

    return card;
  }
}
