// App 內建瀏覽器（仿 Android Chrome 頂部 Omnibar 設計、系統返回鍵聯動、網址列編輯、電腦版切換與 WAC／E-Learning 自動登入）

import 'dart:async';
import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../../core.dart';
import '../../core/auth/review_demo_account.dart';
import '../../core/config/app_environment.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/services/exam_suite_script_service.dart';
import '../widgets/app_back_button.dart';

enum WebAutoLoginStrategy {
  /// 高醫校務資訊系統（wac.kmu.edu.tw/loginnew.php，包含課表入口與 QR Code 點名連結）
  wac,

  /// 高醫數位學習平台（wm.kmu.edu.tw/moocs，Angular SPA 登入表單；若偵測到驗證碼則自動放棄不介入）
  elearning,
}

/// 內建瀏覽器自動登入設定（僅供無驗證碼的校務系統登入頁使用）
class WebAutoLoginConfig {
  const WebAutoLoginConfig({
    required this.allowedHost,
    required this.requiredPathPrefix,
    required this.userId,
    required this.password,
    this.strategy = WebAutoLoginStrategy.wac,
  });

  final String allowedHost;
  final String requiredPathPrefix;
  final String userId;
  final String password;
  final WebAutoLoginStrategy strategy;

  bool get isValid =>
      allowedHost.trim().isNotEmpty &&
      userId.trim().isNotEmpty &&
      password.isNotEmpty;

  /// 嚴格驗證目標 URL 必須為 HTTPS、完全相符的 Host 與合法路徑前綴（防範釣魚網址與子字串繞過）
  bool matchesUrl(String rawUrl) {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return false;
    if (uri.scheme.toLowerCase() != 'https') return false;
    if (uri.host.toLowerCase() != allowedHost.toLowerCase()) return false;
    if (requiredPathPrefix.isNotEmpty &&
        !uri.path.toLowerCase().startsWith(requiredPathPrefix.toLowerCase())) {
      return false;
    }
    return true;
  }
}

class InAppWebViewPage extends ConsumerStatefulWidget {
  const InAppWebViewPage({
    required this.url,
    required this.title,
    this.autoLogin,
    super.key,
  });

  final String url;
  final String title;
  final WebAutoLoginConfig? autoLogin;

  static Future<void> open(
    BuildContext context, {
    required String url,
    required String title,
    WebAutoLoginConfig? autoLogin,
  }) async {
    if (kIsWeb) {
      final uri = Uri.tryParse(url);
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
      return;
    }
    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => InAppWebViewPage(
          url: url,
          title: title,
          autoLogin: autoLogin,
        ),
      ),
    );
  }

  /// 解析目前網址對應的自動登入設定；示範帳號與 Web 模擬器一律回傳 null，避免送出假帳密到校方網站
  static WebAutoLoginConfig? resolveAutoLoginConfig({
    required String rawUrl,
    WebAutoLoginConfig? explicit,
    Map<String, String>? credentials,
    bool? isWebSimulatorOverride,
  }) {
    final isWebSim = isWebSimulatorOverride ?? AppEnvironment.isWebSimulator;
    if (isWebSim) return null;

    if (explicit != null) {
      if (ReviewDemoAccount.isDemoUser(explicit.userId)) return null;
      if (explicit.isValid && explicit.matchesUrl(rawUrl)) {
        return explicit;
      }
    }

    if (credentials == null) return null;
    final userId = (credentials['userId'] ?? '').trim();
    final password = credentials['password'] ?? '';
    if (userId.isEmpty ||
        password.isEmpty ||
        ReviewDemoAccount.isDemoUser(userId)) {
      return null;
    }

    final uri = Uri.tryParse(rawUrl);
    if (uri == null || uri.scheme.toLowerCase() != 'https') return null;
    final host = uri.host.toLowerCase();

    if (host == 'wac.kmu.edu.tw') {
      return WebAutoLoginConfig(
        allowedHost: 'wac.kmu.edu.tw',
        requiredPathPrefix: '',
        userId: userId,
        password: password,
        strategy: WebAutoLoginStrategy.wac,
      );
    }

    if (host == 'wm.kmu.edu.tw') {
      return WebAutoLoginConfig(
        allowedHost: 'wm.kmu.edu.tw',
        requiredPathPrefix: '',
        userId: userId,
        password: password,
        strategy: WebAutoLoginStrategy.elearning,
      );
    }

    return null;
  }

  static List<XTypeGroup> buildFileSelectorTypeGroups(
    List<String> acceptTypes,
  ) {
    final mimeTypes = <String>{};
    final extensions = <String>{};

    for (final raw in acceptTypes) {
      for (final part in raw.split(',')) {
        final token = part.trim().toLowerCase();
        if (token.isEmpty) continue;
        if (token == '*/*' || token == '*') {
          return const <XTypeGroup>[];
        }
        if (token.contains('/')) {
          mimeTypes.add(token);
        } else {
          final ext = token.startsWith('.') ? token.substring(1) : token;
          if (ext.isNotEmpty) {
            extensions.add(ext);
          }
        }
      }
    }

    if (mimeTypes.isEmpty && extensions.isEmpty) {
      return const <XTypeGroup>[];
    }

    return <XTypeGroup>[
      XTypeGroup(
        mimeTypes: mimeTypes.isEmpty ? null : mimeTypes.toList(),
        extensions: extensions.isEmpty ? null : extensions.toList(),
      ),
    ];
  }

  static String toAndroidWebViewFileUri(String rawPath) {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty) return '';
    final lower = trimmed.toLowerCase();
    if (lower.startsWith('file://') || lower.startsWith('content://')) {
      return trimmed;
    }
    return Uri.file(trimmed).toString();
  }

  @override
  ConsumerState<InAppWebViewPage> createState() => _InAppWebViewPageState();
}

class _InAppWebViewPageState extends ConsumerState<InAppWebViewPage> {
  static const String _desktopUserAgent =
      'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';
  static const MethodChannel _downloadChannel = MethodChannel(
    'com.potatossever.ikmuplus/webview_download',
  );
  static const String _blobDownloadChannelName = 'IkmuBlobDownload';

  late final WebViewController _controller;
  late final TextEditingController _urlController;
  final FocusNode _urlFocusNode = FocusNode();
  int? _androidWebViewId;

  double _progress = 0;
  String _currentUrl = '';
  bool _canGoBack = false;
  bool _canGoForward = false;
  final Map<WebAutoLoginStrategy, DateTime> _lastAutoLoginAttempt =
      <WebAutoLoginStrategy, DateTime>{};
  static const Duration _autoLoginCooldown = Duration(seconds: 12);
  bool _isAutoLoggingIn = false;
  bool _isEditingUrl = false;
  bool _desktopMode = false;
  bool _examSuiteEnabled = false;

  static const String _examSuitePrefKey = 'elearning_exam_suite_enabled';

  // 防 WAC 中繼轉址返回死循環追蹤（模擬 Chrome 的 History Manipulation Intervention）
  String? _lastBackOriginUrl;
  DateTime? _lastBackAt;
  bool _sawIntermediateUrlAfterBack = false;
  bool _allowPopOnBackTrap = false;
  int _backBounceCount = 0;

  static const Set<String> _allowedExternalSchemes = <String>{
    'mailto',
    'tel',
    'sms',
  };

  /// 與導覽攔截一致的 URL scheme 驗證與 HTTP -> HTTPS 升級
  static Uri? _normalizeWebViewUri(String rawUrl) {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null) return null;
    final scheme = uri.scheme.toLowerCase();
    if (scheme == 'https' || scheme == 'about') {
      return uri;
    }
    if (scheme == 'http') {
      return uri.replace(scheme: 'https');
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    final rawInitialUri = Uri.tryParse(widget.url.trim());
    final initialScheme = rawInitialUri?.scheme.toLowerCase();
    final safeInitialUri = _normalizeWebViewUri(widget.url);

    _currentUrl = safeInitialUri?.toString() ?? 'about:blank';
    _urlController = TextEditingController(text: _currentUrl);
    _urlFocusNode.addListener(_onUrlFocusChanged);
    _loadExamSuitePref();

    _controller = WebViewController();
    unawaited(
      _initializeWebView(
        safeInitialUri: safeInitialUri,
        rawInitialUri: rawInitialUri,
        initialScheme: initialScheme,
      ),
    );
  }

  Future<void> _initializeWebView({
    required Uri? safeInitialUri,
    required Uri? rawInitialUri,
    required String? initialScheme,
  }) async {
    await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _controller.addJavaScriptChannel(
      _blobDownloadChannelName,
      onMessageReceived: _handleBlobDownloadMessage,
    );
    await _controller.setNavigationDelegate(
      NavigationDelegate(
        onProgress: (progress) {
          if (!mounted) return;
          setState(() => _progress = progress / 100.0);
        },
        onUrlChange: (change) async {
          final nextUrl = change.url;
          if (nextUrl == null || nextUrl.isEmpty || !mounted) return;
          final canBack = await _controller.canGoBack();
          final canForward = await _controller.canGoForward();
          if (!mounted) return;
          setState(() {
            _currentUrl = nextUrl;
            if (!_isEditingUrl) _urlController.text = nextUrl;
            _canGoBack = canBack;
            _canGoForward = canForward;
          });
          await _checkBackRedirectTrap(nextUrl);
        },
        onPageStarted: (url) {
          if (!mounted) return;
          setState(() {
            _currentUrl = url;
            if (!_isEditingUrl) _urlController.text = url;
            _progress = 0.08;
          });
          _checkBackRedirectTrap(url);
        },
        onPageFinished: (url) async {
          final canBack = await _controller.canGoBack();
          final canForward = await _controller.canGoForward();
          if (!mounted) return;
          setState(() {
            _currentUrl = url;
            if (!_isEditingUrl) _urlController.text = url;
            _progress = 1.0;
            _canGoBack = canBack;
            _canGoForward = canForward;
            if (_isAutoLoggingIn &&
                (!url.toLowerCase().contains('login') ||
                    Uri.tryParse(url)?.host.toLowerCase() != 'wac.kmu.edu.tw')) {
              _isAutoLoggingIn = false;
            }
          });

          await _checkBackRedirectTrap(url);
          await _injectExamSuiteIfEnabled(url);
          await _tryAutoLoginIfMatched(url);
        },
        onNavigationRequest: (request) async {
          final uri = Uri.tryParse(request.url);
          if (uri == null) return NavigationDecision.prevent;
          final scheme = uri.scheme.toLowerCase();
          if (scheme == 'https' || scheme == 'about') {
            return NavigationDecision.navigate;
          }
          if (scheme == 'http') {
            // 自動升級為 HTTPS，避免明文傳輸
            final upgraded = uri.replace(scheme: 'https');
            await _controller.loadRequest(upgraded);
            return NavigationDecision.prevent;
          }
          // 僅允許安全外部通訊 Scheme，阻擋 file:/javascript:/intent: 等高風險 Scheme
          if (_allowedExternalSchemes.contains(scheme)) {
            try {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            } catch (_) {}
          }
          return NavigationDecision.prevent;
        },
      ),
    );

    final platform = _controller.platform;
    if (platform is AndroidWebViewController) {
      await platform.setAllowFileAccess(true);
      await platform.setAllowContentAccess(true);
      await platform.setOnShowFileSelector(_handleAndroidFileSelector);
      _androidWebViewId = platform.webViewIdentifier;
      _downloadChannel.setMethodCallHandler(_handleNativeDownloadEvent);
      try {
        await _downloadChannel.invokeMethod<bool>(
          'attachDownloadListener',
          <String, Object>{'webViewId': platform.webViewIdentifier},
        );
      } catch (e) {
        logger.w('[InAppWebView] 掛載下載監聽失敗: $e');
      }
    }

    if (safeInitialUri != null) {
      await _controller.loadRequest(safeInitialUri);
    } else if (rawInitialUri != null &&
        initialScheme != null &&
        _allowedExternalSchemes.contains(initialScheme)) {
      await _controller.loadRequest(Uri.parse('about:blank'));
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          await launchUrl(rawInitialUri, mode: LaunchMode.externalApplication);
        } catch (_) {}
      });
    } else {
      logger.w(
        '[InAppWebView] 已阻擋不安全的初始網址 scheme: ${initialScheme ?? 'invalid'}',
      );
      await _controller.loadRequest(Uri.parse('about:blank'));
    }
  }

  Future<List<String>> _handleAndroidFileSelector(
    FileSelectorParams params,
  ) async {
    try {
      final typeGroups = InAppWebViewPage.buildFileSelectorTypeGroups(
        params.acceptTypes,
      );
      if (params.mode == FileSelectorMode.openMultiple) {
        final files = await openFiles(acceptedTypeGroups: typeGroups);
        return files
            .map((f) => InAppWebViewPage.toAndroidWebViewFileUri(f.path))
            .where((u) => u.isNotEmpty)
            .toList();
      }
      final file = await openFile(acceptedTypeGroups: typeGroups);
      if (file == null) return const <String>[];
      final uri = InAppWebViewPage.toAndroidWebViewFileUri(file.path);
      return uri.isEmpty ? const <String>[] : <String>[uri];
    } catch (e) {
      logger.w('[InAppWebView] 選取上傳檔案失敗: $e');
      return const <String>[];
    }
  }

  Future<void> _handleNativeDownloadEvent(MethodCall call) async {
    if (call.method != 'onDownloadEvent' || !mounted) return;
    final args = call.arguments;
    if (args is! Map) return;
    final status = args['status']?.toString() ?? '';
    final fileName = args['fileName']?.toString() ?? 'download';
    final l10n = AppLocalizations.of(context);

    switch (status) {
      case 'started':
        _showDownloadSnackBar(l10n.webViewDownloadStarted(fileName));
      case 'completed':
        _showDownloadSnackBar(l10n.webViewDownloadCompleted(fileName));
      case 'failed':
        _showDownloadSnackBar(l10n.webViewDownloadFailed(fileName));
      case 'blob_or_data':
        final url = args['url']?.toString() ?? '';
        final mimeType =
            args['mimeType']?.toString() ?? 'application/octet-stream';
        await _handleBlobOrDataDownload(url, fileName, mimeType);
    }
  }

  void _showDownloadSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleBlobOrDataDownload(
    String url,
    String fileName,
    String mimeType,
  ) async {
    final l10n = AppLocalizations.of(context);
    final lower = url.toLowerCase();
    if (lower.startsWith('data:')) {
      try {
        final bytes = UriData.parse(url).contentAsBytes();
        _showDownloadSnackBar(l10n.webViewDownloadStarted(fileName));
        final savedName = await _downloadChannel.invokeMethod<String>(
          'saveDownloadedFile',
          <String, Object>{
            'bytes': bytes,
            'fileName': fileName,
            'mimeType': mimeType,
          },
        );
        _showDownloadSnackBar(
          l10n.webViewDownloadCompleted(savedName ?? fileName),
        );
      } catch (e) {
        logger.w('[InAppWebView] data URL 下載失敗: $e');
        _showDownloadSnackBar(l10n.webViewDownloadFailed(fileName));
      }
      return;
    }

    if (lower.startsWith('blob:')) {
      _showDownloadSnackBar(l10n.webViewDownloadStarted(fileName));
      final encodedUrl = jsonEncode(url);
      final encodedName = jsonEncode(fileName);
      final encodedMime = jsonEncode(mimeType);
      try {
        await _controller.runJavaScript('''
          (function() {
            fetch($encodedUrl)
              .then(function(res) { return res.blob(); })
              .then(function(blob) {
                var reader = new FileReader();
                reader.onloadend = function() {
                  $_blobDownloadChannelName.postMessage(JSON.stringify({
                    fileName: $encodedName,
                    mimeType: blob.type || $encodedMime,
                    dataUrl: reader.result
                  }));
                };
                reader.onerror = function() {
                  $_blobDownloadChannelName.postMessage(JSON.stringify({
                    fileName: $encodedName,
                    error: 'read_error'
                  }));
                };
                reader.readAsDataURL(blob);
              })
              .catch(function(err) {
                $_blobDownloadChannelName.postMessage(JSON.stringify({
                  fileName: $encodedName,
                  error: String(err)
                }));
              });
          })();
        ''');
      } catch (e) {
        logger.w('[InAppWebView] blob URL 下載失敗: $e');
        _showDownloadSnackBar(l10n.webViewDownloadFailed(fileName));
      }
    }
  }

  Future<void> _handleBlobDownloadMessage(JavaScriptMessage message) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    try {
      final payload = jsonDecode(message.message);
      if (payload is! Map) return;
      final fileName = payload['fileName']?.toString() ?? 'download';
      final error = payload['error']?.toString();
      if (error != null && error.isNotEmpty) {
        _showDownloadSnackBar(l10n.webViewDownloadFailed(fileName));
        return;
      }
      final dataUrl = payload['dataUrl']?.toString() ?? '';
      final mimeType =
          payload['mimeType']?.toString() ?? 'application/octet-stream';
      final bytes = UriData.parse(dataUrl).contentAsBytes();
      final savedName = await _downloadChannel.invokeMethod<String>(
        'saveDownloadedFile',
        <String, Object>{
          'bytes': bytes,
          'fileName': fileName,
          'mimeType': mimeType,
        },
      );
      _showDownloadSnackBar(
        l10n.webViewDownloadCompleted(savedName ?? fileName),
      );
    } catch (e) {
      logger.w('[InAppWebView] 儲存 blob 下載檔失敗: $e');
      _showDownloadSnackBar(l10n.webViewDownloadFailed('download'));
    }
  }

  @override
  void dispose() {
    final webViewId = _androidWebViewId;
    if (webViewId != null) {
      _downloadChannel.setMethodCallHandler(null);
      unawaited(
        _downloadChannel
            .invokeMethod<bool>(
              'detachDownloadListener',
              <String, Object>{'webViewId': webViewId},
            )
            .catchError((Object _) => false),
      );
    }
    _urlFocusNode.removeListener(_onUrlFocusChanged);
    _urlController.dispose();
    _urlFocusNode.dispose();
    super.dispose();
  }

  void _onUrlFocusChanged() {
    if (!_urlFocusNode.hasFocus && _isEditingUrl && mounted) {
      setState(() {
        _isEditingUrl = false;
        _urlController.text = _currentUrl;
      });
    }
  }

  Future<void> _loadExamSuitePref() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool(_examSuitePrefKey) ?? false;
      if (!mounted) return;
      setState(() => _examSuiteEnabled = enabled);
      if (enabled) {
        await _injectExamSuiteIfEnabled(_currentUrl);
      }
    } catch (_) {}
  }

  bool _isElearningMoocsUrl(String rawUrl) {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return false;
    return uri.scheme.toLowerCase() == 'https' &&
        uri.host.toLowerCase() == 'wm.kmu.edu.tw' &&
        uri.path.toLowerCase().startsWith('/moocs');
  }

  Future<void> _injectExamSuiteIfEnabled(String url) async {
    if (!_examSuiteEnabled || !_isElearningMoocsUrl(url)) return;
    try {
      final script = await ExamSuiteScriptService.instance.getInjectScript();
      if (script == null || script.isEmpty) return;
      await _controller.runJavaScript(script);
    } catch (_) {}
  }

  Future<void> _toggleExamSuitePanel() async {
    await _injectExamSuiteIfEnabled(_currentUrl);
    try {
      await _controller.runJavaScript('''
        (function() {
          if (document.activeElement && typeof document.activeElement.blur === 'function') {
            document.activeElement.blur();
          }
          var ev = new KeyboardEvent('keydown', {
            key: '`',
            code: 'Backquote',
            keyCode: 192,
            which: 192,
            bubbles: true,
            cancelable: true
          });
          Object.defineProperty(ev, 'keyCode', { get: function() { return 192; } });
          Object.defineProperty(ev, 'which', { get: function() { return 192; } });
          window.dispatchEvent(ev);
        })();
      ''');
    } catch (_) {}
  }

  WebAutoLoginConfig? _resolveAutoLoginConfig(String rawUrl) {
    return InAppWebViewPage.resolveAutoLoginConfig(
      rawUrl: rawUrl,
      explicit: widget.autoLogin,
      credentials: ref.read(currentUserCredentialsProvider),
    );
  }

  Future<void> _tryAutoLoginIfMatched(String url) async {
    final cfg = _resolveAutoLoginConfig(url);
    if (cfg == null || !cfg.isValid) return;

    final lastAttempt = _lastAutoLoginAttempt[cfg.strategy];
    if (lastAttempt != null &&
        DateTime.now().difference(lastAttempt) < _autoLoginCooldown) {
      return;
    }

    if (cfg.strategy == WebAutoLoginStrategy.wac) {
      try {
        final hasForm = await _controller.runJavaScriptReturningResult('''
          (function() {
            return !!(
              document.getElementById('userid') &&
              document.getElementById('password') &&
              document.getElementById('login-form')
            );
          })();
        ''');
        final formPresent = hasForm == true || hasForm.toString() == 'true';
        if (!formPresent) return;
      } catch (_) {
        return;
      }
      _lastAutoLoginAttempt[WebAutoLoginStrategy.wac] = DateTime.now();
      await _runWacAutoLogin(cfg);
      return;
    }

    if (cfg.strategy == WebAutoLoginStrategy.elearning) {
      _lastAutoLoginAttempt[WebAutoLoginStrategy.elearning] = DateTime.now();
      await _runElearningAutoLogin(cfg);
    }
  }

  Future<void> _runWacAutoLogin(WebAutoLoginConfig cfg) async {
    if (mounted) {
      setState(() => _isAutoLoggingIn = true);
    }

    final encodedUser = jsonEncode(cfg.userId.trim());
    final encodedPwd = jsonEncode(cfg.password);

    try {
      await _controller.runJavaScript('''
        (function() {
          var u = document.getElementById('userid');
          var p = document.getElementById('password');
          var f = document.getElementById('login-form');
          if (u && p && f) {
            u.value = $encodedUser;
            p.value = $encodedPwd;
            f.submit();
          }
        })();
      ''');
      Future<void>.delayed(const Duration(seconds: 5), () {
        if (mounted && _isAutoLoggingIn) {
          setState(() => _isAutoLoggingIn = false);
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() => _isAutoLoggingIn = false);
      }
    }
  }

  Future<void> _runElearningAutoLogin(WebAutoLoginConfig cfg) async {
    // 高醫數位學習平台直接使用學號登入（不需加 u 前綴）
    final encodedUser = jsonEncode(cfg.userId.trim());
    final encodedPwd = jsonEncode(cfg.password);

    try {
      // Angular SPA 非同步渲染登入彈窗：
      // 1) 先點擊登入按鈕開啟登入彈窗（若尚未開啟）
      // 2) 以可見的 password 欄位為錨點，於同一表單／彈窗容器內尋找帳號欄位（避免誤抓導覽列隱藏搜尋欄）
      // 3) 若偵測到任何驗證碼欄位則立即停止不介入
      await _controller.runJavaScript('''
        (function() {
          if (window.__ikmuWmTried) return;
          window.__ikmuWmTried = true;
          var attempts = 0;
          var clickedLoginBtn = false;
          var setter = Object.getOwnPropertyDescriptor(
            window.HTMLInputElement.prototype,
            'value'
          ).set;

          function isVisible(el) {
            if (!el) return false;
            var rect = el.getBoundingClientRect();
            return el.offsetParent !== null && rect.width > 0 && rect.height > 0;
          }

          function hasCaptcha(root) {
            if (document.getElementById('captcha')) return true;
            var inputs = (root || document).querySelectorAll('input');
            for (var i = 0; i < inputs.length; i++) {
              var key = (
                (inputs[i].id || '') + ' ' +
                (inputs[i].name || '') + ' ' +
                (inputs[i].getAttribute('formcontrolname') || '')
              ).toLowerCase();
              if (key.indexOf('captcha') !== -1 && isVisible(inputs[i])) {
                return true;
              }
            }
            return false;
          }

          function setVal(el, val) {
            el.focus();
            setter.call(el, val);
            el.dispatchEvent(new Event('input', { bubbles: true }));
            el.dispatchEvent(new Event('change', { bubbles: true }));
            el.dispatchEvent(new Event('blur', { bubbles: true }));
          }

          var timer = setInterval(function() {
            attempts++;
            if (attempts > 25) {
              clearInterval(timer);
              return;
            }
            if (hasCaptcha(document)) {
              clearInterval(timer);
              return;
            }

            // 尋找目前可見的密碼輸入框
            var pwList = document.querySelectorAll('input[type="password"]');
            var p = null;
            for (var i = 0; i < pwList.length; i++) {
              if (isVisible(pwList[i])) {
                p = pwList[i];
                break;
              }
            }

            if (p) {
              var container =
                p.closest('form') ||
                p.closest('[role="dialog"], .modal, .ant-modal, mat-dialog-container, .cdk-overlay-pane') ||
                (p.parentElement && p.parentElement.parentElement && p.parentElement.parentElement.parentElement) ||
                document;

              if (hasCaptcha(container)) {
                clearInterval(timer);
                return;
              }

              // 在同一容器內尋找帳號欄位（排除密碼、隱藏、核取方塊與按鈕）
              var inputs = container.querySelectorAll('input');
              var u = null;
              for (var j = 0; j < inputs.length; j++) {
                var inp = inputs[j];
                if (inp === p || !isVisible(inp)) continue;
                var t = (inp.type || 'text').toLowerCase();
                if (t === 'text' || t === 'email' || t === 'tel' || t === 'search' || t === '') {
                  u = inp;
                  break;
                }
              }

              if (u) {
                clearInterval(timer);
                setVal(u, $encodedUser);
                setVal(p, $encodedPwd);
                setTimeout(function() {
                  if (hasCaptcha(container)) return;
                  var submitBtn = container.querySelector('button[type="submit"], input[type="submit"]');
                  if (!submitBtn) {
                    var btns = container.querySelectorAll('button');
                    for (var k = 0; k < btns.length; k++) {
                      var btxt = (btns[k].innerText || '').trim();
                      if (
                        isVisible(btns[k]) &&
                        (btxt === '登入' || btxt === 'Login' || btxt === 'Sign in')
                      ) {
                        submitBtn = btns[k];
                        break;
                      }
                    }
                  }
                  if (submitBtn && !submitBtn.disabled) {
                    submitBtn.click();
                  }
                }, 260);
                return;
              }
            }

            // 尚未開啟登入彈窗：點擊頁面上的 Login / 登入按鈕
            if (!clickedLoginBtn && attempts >= 2) {
              var navBtns = document.querySelectorAll('button, a');
              for (var m = 0; m < navBtns.length; m++) {
                var txt = (navBtns[m].innerText || '').trim();
                if (
                  isVisible(navBtns[m]) &&
                  (txt === '登入' || txt === 'Login' || txt === 'Sign in')
                ) {
                  clickedLoginBtn = true;
                  navBtns[m].click();
                  break;
                }
              }
            }
          }, 350);
        })();
      ''');
    } catch (_) {}
  }

  bool get _isHttps => _currentUrl.toLowerCase().startsWith('https://');

  ({String host, String rest}) get _formattedOmnibarParts {
    final uri = Uri.tryParse(_currentUrl);
    if (uri == null || uri.host.isEmpty) {
      return (host: _currentUrl, rest: '');
    }
    final portPart = uri.hasPort ? ':${uri.port}' : '';
    final pathPart = (uri.path == '/' && !uri.hasQuery && !uri.hasFragment)
        ? ''
        : uri.path;
    final queryPart = uri.hasQuery ? '?${uri.query}' : '';
    final fragmentPart = uri.hasFragment ? '#${uri.fragment}' : '';
    return (
      host: '${uri.host}$portPart',
      rest: '$pathPart$queryPart$fragmentPart',
    );
  }

  void _startEditingUrl() {
    setState(() {
      _isEditingUrl = true;
      _urlController.text = _currentUrl;
      _urlController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _urlController.text.length,
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _urlFocusNode.requestFocus();
    });
  }

  void _stopEditingUrl() {
    _urlFocusNode.unfocus();
    setState(() {
      _isEditingUrl = false;
      _urlController.text = _currentUrl;
    });
  }

  Future<void> _submitUrl(String raw) async {
    final trimmed = raw.trim();
    _urlFocusNode.unfocus();
    if (trimmed.isEmpty) {
      setState(() {
        _isEditingUrl = false;
        _urlController.text = _currentUrl;
      });
      return;
    }

    // 支援完整網址、省略協定的網域（如 google.com），以及關鍵字直接以 Google 搜尋
    Uri? targetUri;
    final hasWhitespace = RegExp(r'\s').hasMatch(trimmed);
    if (!hasWhitespace &&
        (trimmed.contains('://') ||
            trimmed.contains('.') ||
            trimmed.startsWith('localhost'))) {
      final normalized =
          trimmed.contains('://') ? trimmed : 'https://$trimmed';
      final parsed = Uri.tryParse(normalized);
      if (parsed != null &&
          parsed.host.isNotEmpty &&
          (parsed.scheme == 'http' || parsed.scheme == 'https')) {
        targetUri = parsed.scheme == 'http'
            ? parsed.replace(scheme: 'https')
            : parsed;
      }
    }

    targetUri ??= Uri.https(
      'www.google.com',
      '/search',
      <String, String>{'q': trimmed},
    );

    setState(() {
      _isEditingUrl = false;
      _currentUrl = targetUri.toString();
      _urlController.text = _currentUrl;
      _progress = 0.08;
    });

    try {
      await _controller.loadRequest(targetUri);
    } catch (_) {}
  }

  bool _urlsEquivalent(String a, String b) {
    if (a == b) return true;
    final ua = Uri.tryParse(a);
    final ub = Uri.tryParse(b);
    if (ua == null || ub == null) return false;
    return ua.scheme == ub.scheme &&
        ua.host.toLowerCase() == ub.host.toLowerCase() &&
        ua.path == ub.path &&
        ua.query == ub.query;
  }

  void _clearBackTracking() {
    _lastBackOriginUrl = null;
    _lastBackAt = null;
    _sawIntermediateUrlAfterBack = false;
    _allowPopOnBackTrap = false;
    _backBounceCount = 0;
  }

  Future<void> _checkBackRedirectTrap(String url) async {
    final origin = _lastBackOriginUrl;
    final backAt = _lastBackAt;
    if (origin == null || backAt == null) return;

    // 超過 2.8 秒視為使用者已恢復正常瀏覽
    if (DateTime.now().difference(backAt) > const Duration(milliseconds: 2800)) {
      _clearBackTracking();
      return;
    }

    if (!_urlsEquivalent(url, origin)) {
      _sawIntermediateUrlAfterBack = true;

      // 若已自動登入 WAC 後按返回落回 loginnew.php，自動跳過登入頁或直接退出瀏覽器
      final cfg = _resolveAutoLoginConfig(url);
      if (_lastAutoLoginAttempt.containsKey(WebAutoLoginStrategy.wac) &&
          cfg != null &&
          cfg.strategy == WebAutoLoginStrategy.wac &&
          url.toLowerCase().contains('login')) {
        if (_backBounceCount >= 3) {
          _clearBackTracking();
          return;
        }
        _backBounceCount++;
        _lastBackAt = DateTime.now();
        if (await _controller.canGoBack()) {
          await _controller.goBack();
        } else if (_allowPopOnBackTrap && mounted) {
          _clearBackTracking();
          _popPageOrGoHome();
        } else {
          _clearBackTracking();
        }
      }
      return;
    }

    // 剛按下返回經過中繼頁後，極短時間內又被自動導回原本頁面 → 偵測到 Redirect Trap！
    if (_sawIntermediateUrlAfterBack) {
      if (_backBounceCount >= 3) {
        _clearBackTracking();
        return;
      }
      _backBounceCount++;
      _sawIntermediateUrlAfterBack = false;
      _lastBackAt = DateTime.now();

      try {
        final rawLen = await _controller
            .runJavaScriptReturningResult('window.history.length');
        final historyLen = int.tryParse(rawLen.toString()) ?? 0;
        if (historyLen > 2) {
          // 一次跳過「目前頁 + 中繼轉址頁」，直接退回真正的前一頁（等同快速連滑兩次返回）
          await _controller.runJavaScript('window.history.go(-2);');
          return;
        }
      } catch (_) {}

      if (_allowPopOnBackTrap && mounted) {
        _clearBackTracking();
        _popPageOrGoHome();
      } else {
        _clearBackTracking();
      }
    }
  }

  void _popPageOrGoHome() {
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      AppBackButton.goHome(context);
    }
  }

  Future<void> _goBack({bool allowPopPage = false}) async {
    if (await _controller.canGoBack()) {
      _lastBackOriginUrl = _currentUrl;
      _lastBackAt = DateTime.now();
      _sawIntermediateUrlAfterBack = false;
      _allowPopOnBackTrap = allowPopPage;
      _backBounceCount = 0;

      await _controller.goBack();
      final canBack = await _controller.canGoBack();
      final canForward = await _controller.canGoForward();
      if (mounted) {
        setState(() {
          _canGoBack = canBack;
          _canGoForward = canForward;
        });
      }
      return;
    }
    if (allowPopPage && mounted) {
      _popPageOrGoHome();
    }
  }

  Future<void> _goForward() async {
    if (await _controller.canGoForward()) {
      await _controller.goForward();
      final canBack = await _controller.canGoBack();
      final canForward = await _controller.canGoForward();
      if (mounted) {
        setState(() {
          _canGoBack = canBack;
          _canGoForward = canForward;
        });
      }
    }
  }

  Future<void> _toggleDesktopMode() async {
    final next = !_desktopMode;
    setState(() => _desktopMode = next);
    await _controller.setUserAgent(next ? _desktopUserAgent : null);
    await _controller.reload();
  }

  Future<void> _openExternal() async {
    final uri = Uri.tryParse(_currentUrl);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  Future<void> _copyUrl() async {
    await Clipboard.setData(ClipboardData(text: _currentUrl));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).l10nAuto_65c1c580),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showChromeMenu(BuildContext context, bool isEn) async {
    final cs = Theme.of(context).colorScheme;
    final box = context.findRenderObject() as RenderBox?;
    final overlay =
        Navigator.of(context).overlay?.context.findRenderObject() as RenderBox?;
    if (box == null || overlay == null) return;

    final pos = RelativeRect.fromRect(
      Rect.fromPoints(
        box.localToGlobal(Offset(box.size.width - 12, 48), ancestor: overlay),
        box.localToGlobal(Offset(box.size.width, 56), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    final action = await showMenu<String>(
      context: context,
      position: pos,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      items: <PopupMenuEntry<String>>[
        // Chrome 招牌頂部圖示操作列（不使用 enabled: false，避免整個圖示列變灰）
        _ChromeActionStripMenuEntry(
          canGoBack: _canGoBack,
          canGoForward: _canGoForward,
          isEn: isEn,
          onSelect: (value) => Navigator.pop(context, value),
        ),
        const PopupMenuDivider(height: 8),
        PopupMenuItem<String>(
          value: 'desktop',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              _desktopMode
                  ? Icons.desktop_windows_rounded
                  : Icons.desktop_windows_outlined,
              size: 20,
              color: _desktopMode ? cs.primary : cs.onSurface,
            ),
            title: Text(AppLocalizations.of(context).l10nAuto_7077fed0),
            trailing: Icon(
              _desktopMode
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              size: 20,
              color: _desktopMode ? cs.primary : cs.onSurfaceVariant,
            ),
          ),
        ),
        PopupMenuItem<String>(
          value: 'external',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading:
                Icon(Icons.open_in_browser_rounded, size: 20, color: cs.onSurface),
            title: Text(AppLocalizations.of(context).l10nAuto_e7892ecc),
          ),
        ),
        if (_examSuiteEnabled && _isElearningMoocsUrl(_currentUrl))
          PopupMenuItem<String>(
            value: 'exam_suite',
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.extension_rounded, size: 20, color: cs.primary),
              title: Text(AppLocalizations.of(context).l10nAuto_2b354e68),
            ),
          ),
      ],
    );

    if (!mounted || action == null) return;
    switch (action) {
      case 'back':
        await _goBack();
      case 'forward':
        await _goForward();
      case 'reload':
        await _controller.reload();
      case 'copy':
        await _copyUrl();
      case 'desktop':
        await _toggleDesktopMode();
      case 'external':
        await _openExternal();
      case 'exam_suite':
        await _toggleExamSuitePanel();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isLoading = _progress < 1.0;
    final isWide = MediaQuery.sizeOf(context).width >= 600;
    final omnibar = _formattedOmnibarParts;

    final routeCanPop =
        ModalRoute.of(context)?.canPop ?? Navigator.of(context).canPop();

    return PopScope(
      canPop: !_isEditingUrl && !_canGoBack && routeCanPop,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_isEditingUrl) {
          _stopEditingUrl();
          return;
        }
        await _goBack(allowPopPage: true);
      },
      child: Scaffold(
        backgroundColor: cs.surface,
        body: Column(
          children: [
            // Chrome 風格頂部 Omnibar 工具列
            Material(
              color: cs.surface,
              child: SafeArea(
                bottom: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 52,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          children: [
                            // 編輯網址時左側改為「取消編輯返回鍵」，一般瀏覽時為「關閉瀏覽器」，避免同時出現兩個 X
                            IconButton(
                              icon: Icon(
                                _isEditingUrl
                                    ? Icons.arrow_back_rounded
                                    : Icons.close_rounded,
                                size: 21,
                              ),
                              tooltip: _isEditingUrl
                                  ? (AppLocalizations.of(context).l10nAuto_54614be2)
                                  : (AppLocalizations.of(context).commonClose),
                              visualDensity: VisualDensity.compact,
                              onPressed: _isEditingUrl
                                  ? _stopEditingUrl
                                  : () => AppBackButton.goHome(context),
                            ),
                            // 寬螢幕（平板／橫向）仿 Chrome 完整左側導覽列：上一頁、下一頁、重新整理
                            if (isWide && !_isEditingUrl) ...[
                              IconButton(
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  size: 20,
                                ),
                                tooltip: AppLocalizations.of(context).l10nAuto_2f707a52,
                                visualDensity: VisualDensity.compact,
                                onPressed: _canGoBack ? _goBack : null,
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 20,
                                ),
                                tooltip: AppLocalizations.of(context).l10nAuto_c6dcefc0,
                                visualDensity: VisualDensity.compact,
                                onPressed: _canGoForward ? _goForward : null,
                              ),
                              IconButton(
                                icon: Icon(
                                  isLoading
                                      ? Icons.stop_rounded
                                      : Icons.refresh_rounded,
                                  size: 20,
                                ),
                                tooltip: isLoading
                                    ? (AppLocalizations.of(context).l10nAuto_2efa7673)
                                    : (AppLocalizations.of(context).commonRefresh),
                                visualDensity: VisualDensity.compact,
                                onPressed: () {
                                  if (isLoading) {
                                    _controller.runJavaScript('window.stop();');
                                    setState(() => _progress = 1.0);
                                  } else {
                                    _controller.reload();
                                  }
                                },
                              ),
                              const SizedBox(width: 4),
                            ],
                            // Chrome 單行圓角膠囊網址列（Omnibar，無雙重框線）
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 140),
                                height: 38,
                                decoration: BoxDecoration(
                                  color: _isEditingUrl
                                      ? cs.surfaceContainerHighest
                                      : cs.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: _isEditingUrl
                                    ? Row(
                                        children: [
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: TextField(
                                              controller: _urlController,
                                              focusNode: _urlFocusNode,
                                              keyboardType: TextInputType.url,
                                              textInputAction:
                                                  TextInputAction.go,
                                              maxLines: 1,
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(fontSize: 14),
                                              decoration: InputDecoration(
                                                hintText: AppLocalizations.of(context).l10nAuto_6d6aba0d,
                                                border: InputBorder.none,
                                                enabledBorder: InputBorder.none,
                                                focusedBorder: InputBorder.none,
                                                errorBorder: InputBorder.none,
                                                disabledBorder:
                                                    InputBorder.none,
                                                filled: false,
                                                isDense: true,
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 8,
                                                ),
                                              ),
                                              onSubmitted: _submitUrl,
                                            ),
                                          ),
                                          ValueListenableBuilder<
                                              TextEditingValue>(
                                            valueListenable: _urlController,
                                            builder: (_, value, __) {
                                              if (value.text.isEmpty) {
                                                return const SizedBox(width: 8);
                                              }
                                              return IconButton(
                                                icon: Icon(
                                                  Icons.cancel_rounded,
                                                  size: 18,
                                                  color: cs.onSurfaceVariant,
                                                ),
                                                tooltip: AppLocalizations.of(context).l10nAuto_dfa53d52,
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints(
                                                  minWidth: 34,
                                                  minHeight: 34,
                                                ),
                                                onPressed: _urlController.clear,
                                              );
                                            },
                                          ),
                                          const SizedBox(width: 2),
                                        ],
                                      )
                                    : InkWell(
                                        borderRadius: BorderRadius.circular(20),
                                        onTap: _startEditingUrl,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                _isHttps
                                                    ? Icons.lock_outline_rounded
                                                    : Icons.info_outline_rounded,
                                                size: 15,
                                                color: _isHttps
                                                    ? cs.onSurfaceVariant
                                                    : cs.error,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text.rich(
                                                  TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        text: omnibar.host,
                                                        style: theme.textTheme
                                                            .bodyMedium
                                                            ?.copyWith(
                                                          fontSize: 13.5,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: cs.onSurface,
                                                        ),
                                                      ),
                                                      if (omnibar
                                                          .rest.isNotEmpty)
                                                        TextSpan(
                                                          text: omnibar.rest,
                                                          style: theme.textTheme
                                                              .bodyMedium
                                                              ?.copyWith(
                                                            fontSize: 13.5,
                                                            color: cs
                                                                .onSurfaceVariant,
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 2),
                            // 編輯網址時隱藏右側工具鈕，讓輸入框完整展開（仿 Chrome）
                            if (!_isEditingUrl) ...[
                              // 手機版右側保留快速重整／停止按鈕（平板版已放在左側）
                              if (!isWide)
                                IconButton(
                                  icon: Icon(
                                    isLoading
                                        ? Icons.stop_rounded
                                        : Icons.refresh_rounded,
                                    size: 20,
                                  ),
                                  tooltip: isLoading
                                      ? (AppLocalizations.of(context).l10nAuto_2efa7673)
                                      : (AppLocalizations.of(context).commonRefresh),
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () {
                                    if (isLoading) {
                                      _controller
                                          .runJavaScript('window.stop();');
                                      setState(() => _progress = 1.0);
                                    } else {
                                      _controller.reload();
                                    }
                                  },
                                ),
                              if (_examSuiteEnabled &&
                                  _isElearningMoocsUrl(_currentUrl))
                                IconButton(
                                  icon: Icon(
                                    Icons.extension_rounded,
                                    size: 20,
                                    color: cs.primary,
                                  ),
                                  tooltip: AppLocalizations.of(context).l10nAuto_2b354e68,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: _toggleExamSuitePanel,
                                ),
                              // Chrome 經典三點功能選單
                              Builder(
                                builder: (menuCtx) => IconButton(
                                  icon: const Icon(
                                    Icons.more_vert_rounded,
                                    size: 21,
                                  ),
                                  tooltip: AppLocalizations.of(context).l10nAuto_b033ae52,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () =>
                                      _showChromeMenu(menuCtx, isEn),
                                ),
                              ),
                            ] else
                              const SizedBox(width: 6),
                          ],
                        ),
                      ),
                    ),
                    // 進度條與底部分隔線
                    SizedBox(
                      height: 2.5,
                      child: isLoading
                          ? LinearProgressIndicator(
                              value: _progress > 0 ? _progress : null,
                              minHeight: 2.5,
                            )
                          : Divider(
                              height: 1,
                              thickness: 0.8,
                              color: cs.outlineVariant.withValues(alpha: 0.45),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            // 網頁主視窗（全螢幕高度，不受底部列遮擋）
            Expanded(
              child: Stack(
                children: [
                  WebViewWidget(controller: _controller),
                  if (_isEditingUrl)
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          _urlFocusNode.unfocus();
                          setState(() => _isEditingUrl = false);
                        },
                        child: const ColoredBox(color: Colors.transparent),
                      ),
                    ),
                  if (_isAutoLoggingIn)
                    Container(
                      color: cs.surface.withValues(alpha: 0.88),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          Text(
                            AppLocalizations.of(context).l10nAuto_a247c22e,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChromeActionStripMenuEntry extends PopupMenuEntry<String> {
  const _ChromeActionStripMenuEntry({
    required this.canGoBack,
    required this.canGoForward,
    required this.isEn,
    required this.onSelect,
  });

  final bool canGoBack;
  final bool canGoForward;
  final bool isEn;
  final ValueChanged<String> onSelect;

  @override
  double get height => 48;

  @override
  bool represents(String? value) => false;

  @override
  State<_ChromeActionStripMenuEntry> createState() =>
      _ChromeActionStripMenuEntryState();
}

class _ChromeActionStripMenuEntryState
    extends State<_ChromeActionStripMenuEntry> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ChromeStripButton(
            icon: Icons.arrow_back_rounded,
            tooltip: AppLocalizations.of(context).l10nAuto_2f707a52,
            enabled: widget.canGoBack,
            onTap: () => widget.onSelect('back'),
          ),
          _ChromeStripButton(
            icon: Icons.arrow_forward_rounded,
            tooltip: AppLocalizations.of(context).l10nAuto_c6dcefc0,
            enabled: widget.canGoForward,
            onTap: () => widget.onSelect('forward'),
          ),
          _ChromeStripButton(
            icon: Icons.link_rounded,
            tooltip: AppLocalizations.of(context).l10nAuto_0fc95715,
            enabled: true,
            onTap: () => widget.onSelect('copy'),
          ),
        ],
      ),
    );
  }
}

class _ChromeStripButton extends StatelessWidget {
  const _ChromeStripButton({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return IconButton(
      icon: Icon(
        icon,
        size: 20,
        color: enabled ? cs.onSurface : cs.onSurface.withValues(alpha: 0.32),
      ),
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: enabled ? onTap : null,
    );
  }
}
