// 單色 Instagram 向量圖示（對齊 Material 3 單色圖示風格）

import 'package:flutter/material.dart';

class InstagramIcon extends StatelessWidget {
  const InstagramIcon({
    super.key,
    this.size = 22,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ??
        IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurfaceVariant;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _InstagramPainter(effectiveColor),
      ),
    );
  }
}

class _InstagramPainter extends CustomPainter {
  const _InstagramPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * s
      ..isAntiAlias = true;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(3 * s, 3 * s, 18 * s, 18 * s),
        Radius.circular(5 * s),
      ),
      strokePaint,
    );
    canvas.drawCircle(Offset(12 * s, 12 * s), 4.2 * s, strokePaint);
    canvas.drawCircle(Offset(17.3 * s, 6.7 * s), 1.2 * s, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _InstagramPainter oldDelegate) =>
      oldDelegate.color != color;
}
