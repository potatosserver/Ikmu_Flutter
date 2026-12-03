// QR Code 掃描點名頁面（掃描高醫 WAC 點名 QR Code 後自動開啟內建瀏覽器並自動登入完成點名）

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
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
    formats: const [BarcodeFormat.qrCode],
  );

  bool _hasHandledScan = false;
  bool _torchOn = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_hasHandledScan) return;
    final raw = capture.barcodes
        .map((b) => b.rawValue?.trim() ?? '')
        .firstWhere((v) => v.isNotEmpty, orElse: () => '');
    if (raw.isEmpty) return;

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
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
            errorBuilder: (context, error, child) {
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
          // 掃描框與提示文字
          IgnorePointer(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 256,
                    height: 256,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: cs.primary,
                        width: 3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
