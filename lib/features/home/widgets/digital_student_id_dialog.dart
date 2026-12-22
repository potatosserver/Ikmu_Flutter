import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr/qr.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/services/wac_gate_qr_service.dart';
import '../../../core/l10n/app_localizations.dart';

const MethodChannel _screenBrightnessChannel =
    MethodChannel('com.potatossever.ikmuplus/irs_monitor');

Future<void> showDigitalStudentIdDialog(
  BuildContext context, {
  required String userId,
  required String password,
  required String userName,
  String deptName = '',
  String grade = '',
  required bool isEn,
}) async {
  if (!kIsWeb) {
    try {
      await _screenBrightnessChannel.invokeMethod<void>(
        'setScreenBrightness',
        <String, dynamic>{'brightness': 1.0},
      );
    } catch (_) {}
  }

  try {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      useRootNavigator: false,
      builder: (_) => _GateQrDialog(
        userId: userId,
        password: password,
        userName: userName,
        deptName: deptName,
        grade: grade,
        isEn: isEn,
      ),
    );
  } finally {
    if (!kIsWeb) {
      try {
        await _screenBrightnessChannel.invokeMethod<void>(
          'setScreenBrightness',
          <String, dynamic>{'brightness': -1.0},
        );
      } catch (_) {}
    }
  }
}

class _GateQrDialog extends StatefulWidget {
  const _GateQrDialog({
    required this.userId,
    required this.password,
    required this.userName,
    required this.deptName,
    required this.grade,
    required this.isEn,
  });

  final String userId;
  final String password;
  final String userName;
  final String deptName;
  final String grade;
  final bool isEn;

  @override
  State<_GateQrDialog> createState() => _GateQrDialogState();
}

class _GateQrDialogState extends State<_GateQrDialog> with SingleTickerProviderStateMixin {
  GateQrResult? _result;
  String? _error;
  bool _isLoading = true;
  // ignore: unused_field
  int _remainingSec = 0;
  int _totalSec = 30;
  Timer? _countdownTimer;
  late final AnimationController _ringController;
  String _resolvedDeptGrade = '';

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(vsync: this, duration: const Duration(seconds: 30));
    _resolvedDeptGrade = [
      if (widget.deptName.trim().isNotEmpty) widget.deptName.trim(),
      if (widget.grade.trim().isNotEmpty)
        AppLocalizations.of(context).l10nAuto_2590ff82(widget.grade.trim()),
    ].join(' · ');
    unawaited(_loadCachedDeptGrade());
    unawaited(_fetchQr());
  }

  (String, String) _splitDeptGrade(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return ('', '');
    final m = RegExp(
      r'^(.*?)(?:\s*[·•]\s*|\s+)((?:\d+|一|二|三|四|五|六|七)\s*年級|Year\s*\d+)$',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (m != null) {
      return (m.group(1)!.trim(), m.group(2)!.trim());
    }
    return (trimmed, '');
  }

  Future<void> _loadCachedDeptGrade() async {
    if (_resolvedDeptGrade.isNotEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString('wac_dept_grade_v2_${widget.userId.trim()}');
      if (mounted && cached != null && cached.trim().isNotEmpty) {
        setState(() => _resolvedDeptGrade = cached.trim());
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _ringController.dispose();
    super.dispose();
  }

  Future<void> _fetchQr() async {
    _countdownTimer?.cancel();
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final res = await WacGateQrService.instance.fetchGateQr(
        userId: widget.userId,
        password: widget.password,
      );
      if (!mounted) return;
      final left = res.remainingSeconds.clamp(1, 120);
      setState(() {
        _result = res;
        _remainingSec = left;
        _totalSec = left > 0 ? left : 30;
        _isLoading = false;
        _error = null;
      });
      _ringController.duration = Duration(seconds: _totalSec);
      _ringController.forward(from: 0.0);
      _startCountdown();

      if (_resolvedDeptGrade.isEmpty) {
        unawaited(
          WacGateQrService.instance
              .fetchStudentDeptGrade(
                userId: widget.userId,
                password: widget.password,
              )
              .then((dept) {
            if (mounted && dept != null && dept.isNotEmpty) {
              setState(() => _resolvedDeptGrade = dept);
            }
          }),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final left = _result?.remainingSeconds ?? 0;
      if (left <= 0) {
        timer.cancel();
        unawaited(_fetchQr());
      } else {
        setState(() => _remainingSec = left);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isEn = widget.isEn;
    final size = MediaQuery.sizeOf(context);
    final isNarrow = size.width < 600;

    final cardWidth = isNarrow
        ? (size.height * 0.72).clamp(430.0, 560.0)
        : 480.0;
    final cardHeight = isNarrow
        ? (size.width - 28).clamp(270.0, 350.0)
        : 296.0;

    final card = Dismissible(
      key: const ValueKey<String>('digital_student_id_dismiss'),
      direction: DismissDirection.vertical,
      onDismissed: (_) => Navigator.of(context).pop(),
      child: _buildStudentIdCard(
        theme,
        cs,
        isEn,
        width: cardWidth,
        height: cardHeight,
      ),
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => Navigator.of(context).pop(),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: isNarrow
                ? RotatedBox(quarterTurns: 1, child: card)
                : card,
          ),
        ),
      ),
    );
  }

  Widget _buildStudentIdCard(
    ThemeData theme,
    ColorScheme cs,
    bool isEn, {
    required double width,
    required double height,
  }) {
    final qrBoxSize = (height - 44).clamp(186.0, 224.0);

    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cs.primaryContainer,
            cs.surfaceContainerHighest,
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 左側：大圓框 QR Code + M3E 貝殼花瓣逆時針波浪倒數外框（點擊圖片重新整理）
          GestureDetector(
            onTap: _isLoading ? null : _fetchQr,
            child: SizedBox(
              width: qrBoxSize,
              height: qrBoxSize,
              child: AnimatedBuilder(
                animation: _ringController,
                builder: (context, child) {
                  final smoothProgress = (_isLoading || _error != null)
                      ? 1.0
                      : (1.0 - _ringController.value).clamp(0.0, 1.0);
                  final warningT =
                      ((0.35 - smoothProgress) / 0.25).clamp(0.0, 1.0);
                  final ringColor = _isLoading
                      ? cs.primary
                      : Color.lerp(cs.primary, cs.error, warningT)!;
                  return CustomPaint(
                    painter: _ScallopedCountdownRingPainter(
                      progress: smoothProgress,
                      phase: _ringController.value * 2 * math.pi * 9.0,
                      color: ringColor,
                      trackColor: cs.onSurface.withValues(alpha: 0.14),
                    ),
                    child: child,
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : _error != null
                            ? Icon(Icons.refresh_rounded, color: cs.error, size: 36)
                            : SizedBox(
                                width: qrBoxSize * 0.62,
                                height: qrBoxSize * 0.62,
                                child: CustomPaint(
                                  painter: _PersonalQrCodePainter(
                                    data: _result!.qrData,
                                  ),
                                ),
                              ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 22),
          // 右側：高雄醫學大學 -> 姓名 + 年級膠囊 -> 科系 -> 學號 -> 條碼
          Expanded(
            child: () {
              final (dept, grade) = _splitDeptGrade(_resolvedDeptGrade);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Icon(Icons.school_rounded, size: 19, color: cs.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context).l10nAuto_89e9ba34,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        widget.userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                      if (grade.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            grade,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: cs.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (dept.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      dept,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    AppLocalizations.of(context).l10nAuto_f70d2f4b(widget.userId),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: CustomPaint(
                    painter: _Code39BarcodePainter(
                      data: widget.userId.trim(),
                    ),
                  ),
                ),
              ],
            );
            }(),
          ),
        ],
      ),
    );
  }
}

class _ScallopedCountdownRingPainter extends CustomPainter {
  _ScallopedCountdownRingPainter({
    required this.progress,
    required this.phase,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final double phase;
  final Color color;
  final Color trackColor;

  Path _buildWavyArcPath(
    Offset center,
    double baseRadius,
    double startAngle,
    double sweepAngle,
    int lobes,
    double amplitude,
  ) {
    final steps = math.max(24, (sweepAngle.abs() * 45).round());
    final path = Path();
    for (int i = 0; i <= steps; i++) {
      final frac = i / steps;
      final angle = startAngle + frac * sweepAngle;
      final r = baseRadius + amplitude * math.sin(lobes * angle + phase);
      final pt = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = math.min(size.width, size.height) / 2 - 5;
    const strokeW = 4.5;
    const lobes = 18;
    final petalFactor = ((0.97 - progress) / 0.04).clamp(0.0, 1.0);
    final amplitude = baseRadius * 0.028 * petalFactor;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    if (progress <= 0.005) {
      canvas.drawPath(
        _buildWavyArcPath(center, baseRadius, -math.pi / 2, 2 * math.pi, lobes, amplitude),
        trackPaint,
      );
      return;
    }

    if (progress >= 0.995) {
      canvas.drawPath(
        _buildWavyArcPath(center, baseRadius, -math.pi / 2, 2 * math.pi, lobes, amplitude),
        activePaint,
      );
      return;
    }

    const gapAngle = 0.10;
    final startAngle = -math.pi / 2 + (1.0 - progress) * 2 * math.pi;
    final sweepAngle = progress * 2 * math.pi;

    // 1. 畫剩餘（已流逝）的灰色波浪軌道
    final inactiveSweep = 2 * math.pi - sweepAngle - gapAngle * 2;
    if (inactiveSweep > 0.05) {
      canvas.drawPath(
        _buildWavyArcPath(
          center,
          baseRadius,
          -math.pi / 2 + gapAngle,
          inactiveSweep,
          lobes,
          amplitude,
        ),
        trackPaint,
      );
    }

    // 2. 畫活躍的彩色波浪弧線
    canvas.drawPath(
      _buildWavyArcPath(center, baseRadius, startAngle, sweepAngle, lobes, amplitude),
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScallopedCountdownRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.phase != phase ||
        oldDelegate.color != color;
  }
}

class _Code39BarcodePainter extends CustomPainter {
  _Code39BarcodePainter({required this.data});

  final String data;

  static const Map<String, String> _code39 = {
    '0': 'nnnwwnwnn', '1': 'wnnwnnnnw', '2': 'nnwwnnnnw',
    '3': 'wnwwnnnnn', '4': 'nnnwwnnnw', '5': 'wnnwwnnnn',
    '6': 'nnwwwnnnn', '7': 'nnnwnnwnw', '8': 'wnnwnnwnn',
    '9': 'nnwwnnwnn', 'A': 'wnnnnwnnw', 'B': 'nnwnnwnnw',
    'C': 'wnwnnwnnn', 'D': 'nnnnwwnnw', 'E': 'wnnnwwnnn',
    'F': 'nnwnwwnnn', 'G': 'nnnnnwwnw', 'H': 'wnnnnwwnn',
    'I': 'nnwnnwwnn', 'J': 'nnnnwwwnn', 'K': 'wnnnnnnww',
    'L': 'nnwnnnnww', 'M': 'wnwnnnnwn', 'N': 'nnnnwnnww',
    'O': 'wnnnwnnwn', 'P': 'nnwnwnnwn', 'Q': 'nnnnnnwww',
    'R': 'wnnnnnwwn', 'S': 'nnwnnnwwn', 'T': 'nnnnwnwwn',
    'U': 'wwnnnnnnw', 'V': 'nwwnnnnnw', 'W': 'wwwnnnnnn',
    'X': 'nwnnwnnnw', 'Y': 'wwnnwnnnn', 'Z': 'nwwnwnnnn',
    '-': 'nwnnnnwnw', '.': 'wwnnnnwnn', ' ': 'nwwnnnwnn',
    '*': 'nwnnwnwnn',
  };

  @override
  void paint(Canvas canvas, Size size) {
    final encoded = '*${data.toUpperCase()}*';
    final modules = <int>[];
    for (int c = 0; c < encoded.length; c++) {
      final pattern = _code39[encoded[c]];
      if (pattern == null) continue;
      for (int i = 0; i < 9; i++) {
        final isBar = i.isEven;
        final w = pattern[i] == 'w' ? 3 : 1;
        for (int k = 0; k < w; k++) {
          modules.add(isBar ? 1 : 0);
        }
      }
      modules.add(0);
    }
    if (modules.isEmpty) return;

    final unitW = size.width / modules.length;
    final paint = Paint()..color = Colors.black;
    for (int i = 0; i < modules.length; i++) {
      if (modules[i] == 1) {
        canvas.drawRect(
          Rect.fromLTWH(i * unitW, 0, unitW + 0.15, size.height),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Code39BarcodePainter oldDelegate) {
    return oldDelegate.data != data;
  }
}

class _PersonalQrCodePainter extends CustomPainter {
  _PersonalQrCodePainter({required String data})
      : _qrImage = QrImage(
          QrCode(
            payload: QrPayload.fromString(data),
            errorCorrectLevel: QrErrorCorrectLevel.high,
          ),
        );

  final QrImage _qrImage;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final count = _qrImage.moduleCount;
    if (count <= 0) return;

    final moduleSize = size.width / count;
    final darkPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    for (int y = 0; y < count; y++) {
      for (int x = 0; x < count; x++) {
        if (_qrImage.isDark(y, x)) {
          canvas.drawRect(
            Rect.fromLTWH(
              x * moduleSize,
              y * moduleSize,
              moduleSize + 0.3,
              moduleSize + 0.3,
            ),
            darkPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PersonalQrCodePainter oldDelegate) => false;
}

