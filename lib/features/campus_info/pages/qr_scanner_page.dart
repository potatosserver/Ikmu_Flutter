// QR Code 掃描點名頁面（掃描高醫 WAC 點名 QR Code 後自動開啟內建瀏覽器並自動登入完成點名）

import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter/material.dart';
import '../../../core/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/auth/review_demo_account.dart';
import '../../../core/config/app_environment.dart';
import '../../../core/providers.dart';
import '../../../shared/pages/in_app_webview_page.dart';
import '../../../shared/widgets/app_back_button.dart';

class QrScannerPage extends ConsumerStatefulWidget {
  const QrScannerPage({
    super.key,
    @visibleForTesting this.controller,
    @visibleForTesting this.showCameraPreview = true,
  });

  final MobileScannerController? controller;
  final bool showCameraPreview;

  /// 依掃描到的網址決定自動登入設定（支援 WAC 與數位學習平台／點名網址）
  @visibleForTesting
  static WebAutoLoginConfig? resolveAutoLoginForScannedUri(
    Uri uri, {
    required String userId,
    required String password,
    required bool canAutoLogin,
  }) {
    if (!canAutoLogin) return null;
    final scheme = uri.scheme.toLowerCase();
    final host = uri.host.toLowerCase();

    if (scheme == 'https' && host == 'wac.kmu.edu.tw') {
      return WebAutoLoginConfig(
        allowedHost: 'wac.kmu.edu.tw',
        requiredPathPrefix: '/loginnew.php',
        userId: userId,
        password: password,
        strategy: WebAutoLoginStrategy.wac,
      );
    }

    if ((scheme == 'https' || scheme == 'http') && host == 'wm.kmu.edu.tw') {
      final isRollcall = InAppWebViewPage.isRollcallUrl(uri.toString());
      return WebAutoLoginConfig(
        allowedHost: 'wm.kmu.edu.tw',
        requiredPathPrefix: isRollcall ? '/mooc/teach/rollcall/' : '',
        userId: InAppWebViewPage.normalizeElearningUserId(userId),
        password: password,
        strategy: isRollcall
            ? WebAutoLoginStrategy.rollcall
            : WebAutoLoginStrategy.elearning,
      );
    }

    return null;
  }

  @override
  ConsumerState<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends ConsumerState<QrScannerPage> {
  late final MobileScannerController _scannerController;
  late final bool _ownsController;

  bool _hasHandledScan = false;
  bool _torchOn = false;
  bool _isAnalyzingImage = false;
  double _zoomScale = 0.0;
  double _baseZoomScale = 0.0;
  Offset? _focusPoint;
  Timer? _focusTimer;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _scannerController = widget.controller!;
      _ownsController = false;
    } else {
      _scannerController = MobileScannerController(
        detectionSpeed: DetectionSpeed.unrestricted,
        facing: CameraFacing.back,
        formats: const [BarcodeFormat.qrCode],
        cameraResolution: const Size(1920, 1080),
        autoZoom: true,
      );
      _ownsController = true;
    }
  }

  @override
  void dispose() {
    _focusTimer?.cancel();
    if (_ownsController) {
      _scannerController.dispose();
    }
    super.dispose();
  }

  Future<void> _handleTapToFocus(TapUpDetails details, Size viewSize) async {
    unawaited(HapticFeedback.selectionClick());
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
              AppLocalizations.of(context).l10nAuto_471c3465,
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
            AppLocalizations.of(context).l10nAuto_06e5e274,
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
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
    try {
      await _scannerController.stop();
    } catch (_) {}

    if (!mounted) return;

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

      final autoLogin = QrScannerPage.resolveAutoLoginForScannedUri(
        uri,
        userId: userId,
        password: password,
        canAutoLogin: canAutoLogin,
      );
      String pageTitle = uri.host;
      final isHttps = uri.scheme.toLowerCase() == 'https';
      final host = uri.host.toLowerCase();
      if (isHttps && host == 'wac.kmu.edu.tw') {
        pageTitle = AppLocalizations.of(context).l10nAuto_46152f50;
      } else if (host == 'wm.kmu.edu.tw') {
        pageTitle = InAppWebViewPage.isRollcallUrl(raw)
            ? AppLocalizations.of(context).l10nAuto_46152f50
            : AppLocalizations.of(context).l10nAuto_a4729e99;
      }

      if (!mounted) return;
      if (kIsWeb) {
        await InAppWebViewPage.open(
          context,
          url: raw,
          title: pageTitle,
          autoLogin: autoLogin,
        );
        if (mounted) {
          setState(() => _hasHandledScan = false);
        }
        return;
      }
      final isPageBasedRoute = ModalRoute.of(context)?.settings is Page<dynamic>;
      final route = MaterialPageRoute<void>(
        builder: (_) => InAppWebViewPage(
          url: raw,
          title: pageTitle,
          autoLogin: autoLogin,
        ),
      );
      if (isPageBasedRoute) {
        await Navigator.of(context, rootNavigator: true).push<void>(route);
        if (mounted) {
          setState(() => _hasHandledScan = false);
        }
        return;
      }
      await Navigator.of(context, rootNavigator: true)
          .pushReplacement<void, void>(route);
      return;
    }

    // 非網址純文字 QR Code：顯示結果並提供複製或繼續掃描
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).l10nAuto_169ae5d0),
        content: SelectableText(raw),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: raw));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(AppLocalizations.of(context).l10nAuto_8697fb1f),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context).l10nAuto_cedefc20),
          ),
        ],
      ),
    );

    if (mounted) {
      setState(() => _hasHandledScan = false);
      try {
        await _scannerController.start();
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: const AppBackButton(),
        backgroundColor: Colors.black.withValues(alpha: 0.45),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        systemOverlayStyle: SystemUiOverlayStyle.light,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context).l10nAuto_873d75c7,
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
            tooltip: AppLocalizations.of(context).l10nAuto_377ee1b6,
            onPressed: () async {
              try {
                await _scannerController.toggleTorch();
                if (mounted) setState(() => _torchOn = !_torchOn);
              } catch (_) {}
            },
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch_outlined),
            tooltip: AppLocalizations.of(context).l10nAuto_e0f3889c,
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
            child: widget.showCameraPreview
                ? MobileScanner(
                    controller: _scannerController,
                    onDetect: _onDetect,
                    errorBuilder: (context, error) {
                      final isPerm = error.errorCode ==
                          MobileScannerErrorCode.permissionDenied;
                      final title = isPerm
                          ? (AppLocalizations.of(context).l10nAuto_e70bb0ff)
                          : (AppLocalizations.of(context).l10nAuto_253caf61);
                      final detail = isPerm
                          ? (AppLocalizations.of(context).l10nAuto_dd0d49b5)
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
                                onPressed: () async {
                                  try {
                                    await _scannerController.start();
                                  } catch (_) {}
                                },
                                icon: const Icon(Icons.refresh_rounded, size: 18),
                                label: Text(
                                  AppLocalizations.of(context).l10nAuto_3ebbd119,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  )
                : const ColoredBox(color: Colors.black),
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
                    AppLocalizations.of(context).l10nAuto_0d6ab349,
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
          // 底部從相簿選圖快捷按鈕（示範／Web 模擬器額外提供模擬掃描按鈕）
          Positioned(
            left: 16,
            right: 16,
            bottom: 28,
            child: SafeArea(
              top: false,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  FilledButton.tonalIcon(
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
                      AppLocalizations.of(context).l10nAuto_c83372bc,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (AppEnvironment.isWebSimulator ||
                      ReviewDemoAccount.isDemoUser(
                        ref.watch(currentUserIdProvider),
                      ))
                    FilledButton.tonalIcon(
                      onPressed: () => _handleScannedRaw(
                        'KMU-DEMO-CHECKIN:115-1-1004:Python 程式設計 (II)',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.primaryContainer,
                        foregroundColor: cs.onPrimaryContainer,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      icon: const Icon(Icons.qr_code_2_rounded, size: 20),
                      label: Text(
                        Localizations.localeOf(context).languageCode == 'en'
                            ? 'Simulate Scan'
                            : '模擬掃描示範',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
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
