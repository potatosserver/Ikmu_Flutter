// QR Code 掃描點名頁面（掃描高醫 WAC 點名 QR Code 後自動開啟內建瀏覽器並自動登入完成點名）

import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/auth/review_demo_account.dart';
import '../../../core/providers.dart';
import '../../../shared/pages/in_app_webview_page.dart';

class QrScannerPage extends ConsumerStatefulWidget {
  const QrScannerPage({super.key});

  @override
  ConsumerState<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends ConsumerState<QrScannerPage> {
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.unrestricted,
    facing: CameraFacing.back,
    formats: const [BarcodeFormat.qrCode],
    cameraResolution: const Size(1920, 1080),
    autoZoom: true,
  );

  bool _hasHandledScan = false;
  bool _torchOn = false;
  bool _isAnalyzingImage = false;
  double _zoomScale = 0.0;
  double _baseZoomScale = 0.0;
  Offset? _focusPoint;
  Timer? _focusTimer;

  @override
  void dispose() {
    _focusTimer?.cancel();
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _handleTapToFocus(TapUpDetails details, Size viewSize) async {
    HapticFeedback.selectionClick();
    _focusTimer?.cancel();
    setState(() {
      _focusPoint = details.localPosition;
    });
    if (viewSize.width > 0 && viewSize.height > 0) {
      final normalized = Offset(
        (details.localPosition.dx / viewSize.width).clamp(0.0, 1.0),
        (details.localPosition.dy / viewSize.height).clamp(0.0, 1.0),
      );
      try {
        await _scannerController.setFocusPoint(normalized);
      } catch (_) {}
    }
    _focusTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() => _focusPoint = null);
      }
    });
  }

  Future<void> _setZoom(double scale) async {
    final clamped = scale.clamp(0.0, 1.0);
    if (mounted) {
      setState(() => _zoomScale = clamped);
    }
    try {
      await _scannerController.setZoomScale(clamped);
    } catch (_) {}
  }

  Future<void> _pickAndAnalyzeImage() async {
    if (_isAnalyzingImage || _hasHandledScan) return;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    setState(() => _isAnalyzingImage = true);

    try {
      const typeGroup = XTypeGroup(
        label: 'images',
        extensions: <String>['png', 'jpg', 'jpeg', 'webp', 'bmp'],
      );
      final file = await openFile(
        acceptedTypeGroups: const <XTypeGroup>[typeGroup],
      );
      if (file == null || !mounted) return;

      final capture = await _scannerController.analyzeImage(file.path);
      if (!mounted) return;

      final raw = capture?.barcodes
              .map((b) => b.rawValue?.trim() ?? '')
              .firstWhere((v) => v.isNotEmpty, orElse: () => '') ??
          '';

      if (raw.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEn ? 'No QR code found in the selected image' : '圖片中未偵測到 QR Code',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      await _handleScannedRaw(raw);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEn ? 'Unable to read the selected image' : '無法辨識所選圖片',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isAnalyzingImage = false);
      }
    }
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_hasHandledScan) return;
    final raw = capture.barcodes
        .map((b) => b.rawValue?.trim() ?? '')
        .firstWhere((v) => v.isNotEmpty, orElse: () => '');
    if (raw.isEmpty) return;

    await _handleScannedRaw(raw);
  }

  Future<void> _handleScannedRaw(String raw) async {
    if (_hasHandledScan) return;
    _hasHandledScan = true;
    await HapticFeedback.mediumImpact();
    await _scannerController.stop();

    if (!mounted) return;
    final isEn = Localizations.localeOf(context).languageCode == 'en';

    final uri = Uri.tryParse(raw);
    final isHttp =
        uri != null && (uri.scheme == 'http' || uri.scheme == 'https');

    if (isHttp) {
      final auth = ref.read(authControllerProvider);
      final userId = auth.userId ?? '';
      final password = auth.password ?? '';
      final canAutoLogin = userId.isNotEmpty &&
          password.isNotEmpty &&
          !ReviewDemoAccount.isDemoUser(userId);

      WebAutoLoginConfig? autoLogin;
      String pageTitle = uri.host;
      final isHttps = uri.scheme.toLowerCase() == 'https';
      final host = uri.host.toLowerCase();
      if (isHttps && host == 'wac.kmu.edu.tw') {
        pageTitle = isEn ? 'KMU Attendance' : '高醫課堂點名';
        if (canAutoLogin) {
          autoLogin = WebAutoLoginConfig(
            allowedHost: 'wac.kmu.edu.tw',
            requiredPathPrefix: '/loginnew.php',
            userId: userId,
            password: password,
            strategy: WebAutoLoginStrategy.wac,
          );
        }
      } else if (isHttps && host == 'wm.kmu.edu.tw') {
        pageTitle = isEn ? 'KMU E-Learning' : '高醫數位學習平台';
        if (canAutoLogin) {
          autoLogin = WebAutoLoginConfig(
            allowedHost: 'wm.kmu.edu.tw',
            requiredPathPrefix: '/moocs',
            userId: userId,
            password: password,
            strategy: WebAutoLoginStrategy.elearning,
          );
        }
      }

      if (!mounted) return;
      await Navigator.of(context, rootNavigator: true).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => InAppWebViewPage(
            url: raw,
            title: pageTitle,
            autoLogin: autoLogin,
          ),
        ),
      );
      return;
    }

    // 非網址純文字 QR Code：顯示結果並提供複製或繼續掃描
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEn ? 'Scanned Content' : '掃描結果'),
        content: SelectableText(raw),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: raw));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(isEn ? 'Copy' : '複製'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isEn ? 'Scan Again' : '繼續掃描'),
          ),
        ],
      ),
    );

    if (mounted) {
      setState(() => _hasHandledScan = false);
      await _scannerController.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black.withValues(alpha: 0.45),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        systemOverlayStyle: SystemUiOverlayStyle.light,
        elevation: 0,
        title: Text(
          isEn ? 'Scan Attendance QR' : '掃描點名 QR Code',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
            ),
            tooltip: isEn ? 'Flashlight' : '手電筒',
            onPressed: () async {
              try {
                await _scannerController.toggleTorch();
                if (mounted) setState(() => _torchOn = !_torchOn);
              } catch (_) {}
            },
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch_outlined),
            tooltip: isEn ? 'Switch camera' : '切換鏡頭',
            onPressed: () async {
              try {
                await _scannerController.switchCamera();
              } catch (_) {}
            },
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTapUp: (details) =>
                _handleTapToFocus(details, MediaQuery.sizeOf(context)),
            onScaleStart: (_) => _baseZoomScale = _zoomScale,
            onScaleUpdate: (details) {
              if (details.pointerCount < 2) return;
              final next =
                  (_baseZoomScale + (details.scale - 1.0) * 0.45).clamp(0.0, 1.0);
              _setZoom(next);
            },
            child: MobileScanner(
              controller: _scannerController,
              onDetect: _onDetect,
              errorBuilder: (context, error) {
                final isPerm =
                    error.errorCode == MobileScannerErrorCode.permissionDenied;
                final title = isPerm
                    ? (isEn ? 'Camera permission required' : '需要相機權限')
                    : (isEn ? 'Unable to start camera' : '無法啟動相機');
                final detail = isPerm
                    ? (isEn
                        ? 'Please allow camera access in system settings to scan QR codes.'
                        : '請允許相機權限以掃描課堂點名 QR Code。')
                    : (error.errorDetails?.message ??
                        error.errorCode.message);
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.videocam_off_rounded,
                          color: Colors.white70,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          detail,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: () => _scannerController.start(),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: Text(isEn ? 'Retry' : '重新嘗試'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // 半透明遮罩 + 精緻圓角 L 型掃描框（無移動橫線）
          IgnorePointer(
            child: CustomPaint(
              size: Size.infinite,
              painter: _ScannerOverlayPainter(
                accentColor: cs.primary,
              ),
            ),
          ),
          // 掃描提示文字（位於掃描框下方）
          IgnorePointer(
            child: Align(
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.only(top: 316),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isEn
                        ? 'Point at KMU roll-call QR code to auto sign-in'
                        : '對準高醫課堂點名 QR Code，掃描後自動登入',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // 點擊對焦動畫框
          if (_focusPoint != null)
            Positioned(
              left: _focusPoint!.dx - 34,
              top: _focusPoint!.dy - 34,
              child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(_focusPoint),
                  tween: Tween(begin: 1.25, end: 1.0),
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  builder: (context, scale, child) {
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: cs.primaryContainer,
                        width: 2.2,
                      ),
                      color: cs.primary.withValues(alpha: 0.14),
                    ),
                  ),
                ),
              ),
            ),
          // 底部從相簿選圖快捷按鈕（雙指捏合即可縮放）
          Positioned(
            left: 0,
            right: 0,
            bottom: 28,
            child: SafeArea(
              top: false,
              child: Center(
                child: FilledButton.tonalIcon(
                  onPressed:
                      _isAnalyzingImage ? null : _pickAndAnalyzeImage,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: 0.65),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  icon: _isAnalyzingImage
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.photo_library_outlined, size: 20),
                  label: Text(
                    isEn ? 'Scan from Gallery' : '從相簿選取 QR Code 圖片',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  _ScannerOverlayPainter({
    required this.accentColor,
  });

  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    const double boxSize = 260;
    const double radius = 26;
    const double cornerLen = 30;

    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: boxSize,
      height: boxSize,
    );
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(radius));

    // 1. 半透明遮罩（中央挖空）
    final overlayPath = Path()
      ..addRect(Offset.zero & size)
      ..addRRect(rrect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      overlayPath,
      Paint()..color = Colors.black.withValues(alpha: 0.52),
    );

    // 2. 極細柔和外框
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // 3. 四角高對比圓角 L 型邊角
    final cornerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.5
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final corners = Path()
      // 左上
      ..moveTo(rect.left, rect.top + cornerLen)
      ..lineTo(rect.left, rect.top + radius)
      ..arcToPoint(
        Offset(rect.left + radius, rect.top),
        radius: const Radius.circular(radius),
      )
      ..lineTo(rect.left + cornerLen, rect.top)
      // 右上
      ..moveTo(rect.right - cornerLen, rect.top)
      ..lineTo(rect.right - radius, rect.top)
      ..arcToPoint(
        Offset(rect.right, rect.top + radius),
        radius: const Radius.circular(radius),
      )
      ..lineTo(rect.right, rect.top + cornerLen)
      // 右下
      ..moveTo(rect.right, rect.bottom - cornerLen)
      ..lineTo(rect.right, rect.bottom - radius)
      ..arcToPoint(
        Offset(rect.right - radius, rect.bottom),
        radius: const Radius.circular(radius),
      )
      ..lineTo(rect.right - cornerLen, rect.bottom)
      // 左下
      ..moveTo(rect.left + cornerLen, rect.bottom)
      ..lineTo(rect.left + radius, rect.bottom)
      ..arcToPoint(
        Offset(rect.left, rect.bottom - radius),
        radius: const Radius.circular(radius),
      )
      ..lineTo(rect.left, rect.bottom - cornerLen);

    canvas.drawPath(corners, glowPaint);
    canvas.drawPath(corners, cornerPaint);
  }

  @override
  bool shouldRepaint(covariant _ScannerOverlayPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor;
}
