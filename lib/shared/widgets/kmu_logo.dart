// 高雄醫學大學 校徽向量元件（完整還原 600x600 SVG：外環 1954 × 7x7 經緯地球 × 盾徽玉山與中文字構）

import 'dart:math' as math;

import 'package:flutter/material.dart';

class KmuLogo extends StatelessWidget {
  const KmuLogo({
    super.key,
    this.size = 96,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _KmuLogoPainter(),
      ),
    );
  }
}

class _KmuLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final scale = side / 600.0;
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(scale, scale);

    const center = Offset(300, 300);

    // 1. 外層柔和底圈 (M3 Style)
    canvas.drawCircle(
      center,
      285,
      Paint()..color = const Color(0xFFF8FAFC),
    );

    // 2. 外環白底 + 淺灰邊框
    canvas.drawCircle(
      center,
      275,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    canvas.drawCircle(
      center,
      275,
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // 3. 地球球體填色與外框
    canvas.drawCircle(
      center,
      226,
      Paint()..color = const Color(0xFFF0F9FF),
    );

    // 4. 經典 7x7 正視角地球經緯線網格
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: 226)),
    );

    final axisPaint = Paint()
      ..color = const Color(0xFF0284C7).withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final linePaint = Paint()
      ..color = const Color(0xFF0284C7).withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    // 經線
    canvas.drawLine(const Offset(300, 74), const Offset(300, 526), axisPaint);
    for (final rx in const [75.0, 140.0, 190.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: center, width: rx * 2, height: 452),
        linePaint,
      );
    }

    // 赤道與平行弧狀緯線
    canvas.drawLine(const Offset(74, 300), const Offset(526, 300), axisPaint);
    _drawArcBetween(canvas, const Offset(81, 245), const Offset(519, 245), 1500, true, linePaint);
    _drawArcBetween(canvas, const Offset(103, 190), const Offset(497, 190), 750, true, linePaint);
    _drawArcBetween(canvas, const Offset(140, 140), const Offset(460, 140), 420, true, linePaint);
    _drawArcBetween(canvas, const Offset(81, 355), const Offset(519, 355), 1500, false, linePaint);
    _drawArcBetween(canvas, const Offset(103, 410), const Offset(497, 410), 750, false, linePaint);
    _drawArcBetween(canvas, const Offset(140, 460), const Offset(460, 460), 420, false, linePaint);

    canvas.drawCircle(
      center,
      226,
      Paint()
        ..color = const Color(0xFF0284C7).withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.restore();

    // 地球深色外輪廓
    canvas.drawCircle(
      center,
      226,
      Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // 5. 上方英文環形字 & 下方正向 1954
    _drawArcText(
      canvas,
      text: 'KAOHSIUNG MEDICAL UNIVERSITY',
      radius: 251,
      topArc: true,
      style: const TextStyle(
        color: Color(0xFF0F172A),
        fontSize: 22,
        fontWeight: FontWeight.w500,
      ),
      letterAngle: 0.095,
    );
    _drawArcText(
      canvas,
      text: '• 1 9 5 4 •',
      radius: 251,
      topArc: false,
      style: const TextStyle(
        color: Color(0xFF0F172A),
        fontSize: 23,
        fontWeight: FontWeight.w700,
        fontStyle: FontStyle.italic,
      ),
      letterAngle: 0.088,
    );

    // 6. 中央盾徽群組
    canvas.save();
    canvas.translate(0, 5);

    // 白色間隙外框
    final outerWhiteShield = Path()
      ..moveTo(300, 488)
      ..cubicTo(283, 488, 139, 233, 134, 216)
      ..cubicTo(126, 193, 139, 144, 167, 144)
      ..lineTo(433, 144)
      ..cubicTo(461, 144, 474, 193, 466, 216)
      ..cubicTo(461, 233, 317, 488, 300, 488)
      ..close();
    canvas.drawPath(outerWhiteShield, Paint()..color = const Color(0xFFFFFFFF));

    // 深藍灰邊框
    final darkNavyShield = Path()
      ..moveTo(300, 480)
      ..cubicTo(285, 480, 145, 230, 140, 215)
      ..cubicTo(133, 195, 145, 150, 170, 150)
      ..lineTo(430, 150)
      ..cubicTo(455, 150, 467, 195, 460, 215)
      ..cubicTo(455, 230, 315, 480, 300, 480)
      ..close();
    canvas.drawPath(darkNavyShield, Paint()..color = const Color(0xFF1E293B));

    // 深海藍上半盾面
    final innerShield = Path()
      ..moveTo(300, 465)
      ..cubicTo(288, 465, 156, 232, 152, 220)
      ..cubicTo(146, 203, 156, 162, 178, 162)
      ..lineTo(422, 162)
      ..cubicTo(444, 162, 454, 203, 448, 220)
      ..cubicTo(444, 232, 312, 465, 300, 465)
      ..close();
    canvas.drawPath(innerShield, Paint()..color = const Color(0xFF1E3A8A));

    // 紅色玉山層 + 白色稜線
    canvas.save();
    canvas.clipPath(innerShield);
    final mountainFill = Path()
      ..moveTo(300, 465)
      ..lineTo(130, 310)
      ..lineTo(185, 270)
      ..lineTo(245, 305)
      ..lineTo(300, 256)
      ..lineTo(355, 305)
      ..lineTo(415, 270)
      ..lineTo(470, 310)
      ..lineTo(470, 480)
      ..lineTo(130, 480)
      ..close();
    canvas.drawPath(mountainFill, Paint()..color = const Color(0xFFB91C1C));

    final ridgePath = Path()
      ..moveTo(140, 305)
      ..lineTo(185, 270)
      ..lineTo(245, 305)
      ..lineTo(300, 256)
      ..lineTo(355, 305)
      ..lineTo(415, 270)
      ..lineTo(460, 305);
    canvas.drawPath(
      ridgePath,
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();

    // 上方橫排漢字：學醫雄高
    _drawCenteredText(
      canvas,
      '學醫雄高',
      const Offset(303, 206),
      const TextStyle(
        color: Color(0xFFFFFFFF),
        fontSize: 38,
        fontWeight: FontWeight.w600,
        letterSpacing: 8,
      ),
    );

    // 下方直排漢字：大 / 學
    _drawCenteredText(
      canvas,
      '大',
      const Offset(300, 342),
      const TextStyle(
        color: Color(0xFFFFFFFF),
        fontSize: 38,
        fontWeight: FontWeight.w600,
      ),
    );
    _drawCenteredText(
      canvas,
      '學',
      const Offset(300, 396),
      const TextStyle(
        color: Color(0xFFFFFFFF),
        fontSize: 38,
        fontWeight: FontWeight.w600,
      ),
    );

    canvas.restore();
    canvas.restore();
  }

  void _drawArcBetween(
    Canvas canvas,
    Offset start,
    Offset end,
    double radius,
    bool clockwise,
    Paint paint,
  ) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..arcToPoint(
        end,
        radius: Radius.circular(radius),
        clockwise: clockwise,
      );
    canvas.drawPath(path, paint);
  }

  void _drawCenteredText(
    Canvas canvas,
    String text,
    Offset center,
    TextStyle style,
  ) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  void _drawArcText(
    Canvas canvas, {
    required String text,
    required double radius,
    required bool topArc,
    required TextStyle style,
    required double letterAngle,
  }) {
    final chars = text.split('');
    if (chars.isEmpty) return;
    final baseAngle = topArc ? -math.pi / 2 : math.pi / 2;

    for (int i = 0; i < chars.length; i++) {
      final offset = i - (chars.length - 1) / 2.0;
      final angle = topArc
          ? baseAngle + offset * letterAngle
          : baseAngle - offset * letterAngle;
      final x = 300 + radius * math.cos(angle);
      final y = 300 + radius * math.sin(angle);

      final tp = TextPainter(
        text: TextSpan(text: chars[i], style: style),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(topArc ? angle + math.pi / 2 : angle - math.pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
