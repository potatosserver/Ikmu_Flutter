// 單色 GitHub Octocat 向量圖示（對齊 Material 3 單色圖示風格）

import 'package:flutter/material.dart';

class GitHubIcon extends StatelessWidget {
  const GitHubIcon({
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
        painter: _GitHubPainter(effectiveColor),
      ),
    );
  }
}

class _GitHubPainter extends CustomPainter {
  const _GitHubPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final path = Path()
      ..moveTo(12 * s, 2 * s)
      ..cubicTo(6.475 * s, 2 * s, 2 * s, 6.475 * s, 2 * s, 12 * s)
      ..cubicTo(2 * s, 16.425 * s, 4.8625 * s, 20.1625 * s, 8.8375 * s, 21.4875 * s)
      ..cubicTo(9.3375 * s, 21.575 * s, 9.525 * s, 21.275 * s, 9.525 * s, 21.0125 * s)
      ..cubicTo(9.525 * s, 20.775 * s, 9.5125 * s, 19.9875 * s, 9.5125 * s, 19.15 * s)
      ..cubicTo(7 * s, 19.6125 * s, 6.35 * s, 18.5375 * s, 6.15 * s, 17.975 * s)
      ..cubicTo(6.0375 * s, 17.6875 * s, 5.55 * s, 16.8 * s, 5.125 * s, 16.5625 * s)
      ..cubicTo(4.775 * s, 16.375 * s, 4.275 * s, 15.9125 * s, 5.1125 * s, 15.9 * s)
      ..cubicTo(5.9 * s, 15.8875 * s, 6.4625 * s, 16.625 * s, 6.65 * s, 16.925 * s)
      ..cubicTo(7.55 * s, 18.4375 * s, 8.9875 * s, 18.0125 * s, 9.5625 * s, 17.75 * s)
      ..cubicTo(9.65 * s, 17.1 * s, 9.9125 * s, 16.6625 * s, 10.2 * s, 16.4125 * s)
      ..cubicTo(7.975 * s, 16.1625 * s, 5.65 * s, 15.3 * s, 5.65 * s, 11.475 * s)
      ..cubicTo(5.65 * s, 10.3875 * s, 6.0375 * s, 9.4875 * s, 6.675 * s, 8.7875 * s)
      ..cubicTo(6.575 * s, 8.5375 * s, 6.225 * s, 7.5125 * s, 6.775 * s, 6.1375 * s)
      ..cubicTo(6.775 * s, 6.1375 * s, 7.6125 * s, 5.875 * s, 9.525 * s, 7.1625 * s)
      ..cubicTo(10.325 * s, 6.9375 * s, 11.175 * s, 6.825 * s, 12.025 * s, 6.825 * s)
      ..cubicTo(12.875 * s, 6.825 * s, 13.725 * s, 6.9375 * s, 14.525 * s, 7.1625 * s)
      ..cubicTo(16.4375 * s, 5.8625 * s, 17.275 * s, 6.1375 * s, 17.275 * s, 6.1375 * s)
      ..cubicTo(17.825 * s, 7.5125 * s, 17.475 * s, 8.5375 * s, 17.375 * s, 8.7875 * s)
      ..cubicTo(18.0125 * s, 9.4875 * s, 18.4 * s, 10.375 * s, 18.4 * s, 11.475 * s)
      ..cubicTo(18.4 * s, 15.3125 * s, 16.0625 * s, 16.1625 * s, 13.8375 * s, 16.4125 * s)
      ..cubicTo(14.2 * s, 16.725 * s, 14.5125 * s, 17.325 * s, 14.5125 * s, 18.2625 * s)
      ..cubicTo(14.5125 * s, 19.6 * s, 14.5 * s, 20.675 * s, 14.5 * s, 21.0125 * s)
      ..cubicTo(14.5 * s, 21.275 * s, 14.6875 * s, 21.5875 * s, 15.1875 * s, 21.4875 * s)
      ..cubicTo(19.1375 * s, 20.1625 * s, 22 * s, 16.4125 * s, 22 * s, 12 * s)
      ..cubicTo(22 * s, 6.475 * s, 17.525 * s, 2 * s, 12 * s, 2 * s)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GitHubPainter oldDelegate) =>
      oldDelegate.color != color;
}
