// 單色 Google Play Store 向量圖示（對齊 Material 3 單色圖示風格）

import 'package:flutter/material.dart';

class GooglePlayIcon extends StatelessWidget {
  const GooglePlayIcon({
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
        painter: _GooglePlayPainter(effectiveColor),
      ),
    );
  }
}

class _GooglePlayPainter extends CustomPainter {
  const _GooglePlayPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // 左側主三角形
    final left = Path()
      ..moveTo(3.6 * s, 2.3 * s)
      ..quadraticBezierTo(3.2 * s, 2.7 * s, 3.2 * s, 3.4 * s)
      ..lineTo(3.2 * s, 20.6 * s)
      ..quadraticBezierTo(3.2 * s, 21.3 * s, 3.6 * s, 21.7 * s)
      ..lineTo(13.3 * s, 12.0 * s)
      ..close();

    // 上側斜切塊
    final top = Path()
      ..moveTo(4.7 * s, 1.8 * s)
      ..lineTo(14.3 * s, 11.4 * s)
      ..lineTo(17.2 * s, 8.5 * s)
      ..lineTo(6.1 * s, 2.1 * s)
      ..quadraticBezierTo(5.3 * s, 1.6 * s, 4.7 * s, 1.8 * s)
      ..close();

    // 下側斜切塊
    final bottom = Path()
      ..moveTo(4.7 * s, 22.2 * s)
      ..quadraticBezierTo(5.3 * s, 22.4 * s, 6.1 * s, 21.9 * s)
      ..lineTo(17.2 * s, 15.5 * s)
      ..lineTo(14.3 * s, 12.6 * s)
      ..close();

    // 右側尖端塊
    final right = Path()
      ..moveTo(18.3 * s, 9.1 * s)
      ..lineTo(15.3 * s, 12.0 * s)
      ..lineTo(18.3 * s, 14.9 * s)
      ..lineTo(20.9 * s, 13.4 * s)
      ..quadraticBezierTo(22.1 * s, 12.7 * s, 22.1 * s, 12.0 * s)
      ..quadraticBezierTo(22.1 * s, 11.3 * s, 20.9 * s, 10.6 * s)
      ..close();

    canvas.drawPath(left, paint);
    canvas.drawPath(top, paint);
    canvas.drawPath(bottom, paint);
    canvas.drawPath(right, paint);
  }

  @override
  bool shouldRepaint(covariant _GooglePlayPainter oldDelegate) =>
      oldDelegate.color != color;
}
