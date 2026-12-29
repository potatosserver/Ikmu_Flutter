// 教學評量頁面（滿版內建 WebView 直開 WAC stum0009_mobile.php，支援既有 Session 與無感自動登入）

import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core.dart';
import '../../../core/api/services/wac_gate_qr_service.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../shared/pages/in_app_webview_page.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../../../shared/widgets/offline_locked_view.dart';

class TeachingEvaluationPage extends ConsumerStatefulWidget {
  const TeachingEvaluationPage({
    super.key,
    @visibleForTesting this.webViewOverride,
    @visibleForTesting this.canGoBackOverride,
    @visibleForTesting this.goBackOverride,
  });

  /// 測試時注入替身 Widget，避免平台 WebView channel 依賴
  final Widget? webViewOverride;

  /// 測試時注入 WebView 是否可返回的狀態判斷
  final bool Function()? canGoBackOverride;

  /// 測試時注入 WebView 返回上一頁行為
  final Future<void> Function()? goBackOverride;

  static const String evaluationUrl =
      'https://wac.kmu.edu.tw/stu/stuaca/stum0009_mobile.php';

  static Uri buildLoginRedirectUri({required bool isEn}) {
    return Uri.parse(
      'https://wac.kmu.edu.tw/loginnew.php?usertype=stu&PNO=stum0009_mobile.php&lang=${isEn ? 'en' : 'zh'}',
    );
  }

  /// 依是否已有 WAC Session Cookie 決定初始載入網址
  @visibleForTesting
  static Uri resolveInitialUri({
    required bool hasWacSession,
    required bool isEn,
  }) {
    return hasWacSession
        ? Uri.parse(evaluationUrl)
        : buildLoginRedirectUri(isEn: isEn);
  }

  /// 判斷是否為 WAC 登入或驗證中繼頁（返回時需跳過）
  @visibleForTesting
  static bool isAuthUrl(String rawUrl) {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return false;
    if (uri.host.toLowerCase() != 'wac.kmu.edu.tw') return false;
    final path = uri.path.toLowerCase();
    return path.startsWith('/loginnew.php') || path.startsWith('/loginchk.php');
  }

  @override
  ConsumerState<TeachingEvaluationPage> createState() =>
      _TeachingEvaluationPageState();
}

class _TeachingEvaluationPageState
    extends ConsumerState<TeachingEvaluationPage> {
  static const Duration _actionCooldown = Duration(seconds: 12);
  static const Set<String> _allowedExternalSchemes = <String>{
    'mailto',
    'tel',
    'sms',
  };

  WebViewController? _controller;
  bool _initialized = false;
  bool _isEn = false;
  DateTime? _lastAutoLoginAttempt;
  DateTime? _lastTimeoutRedirectAt;
  final List<String> _nonAuthHistory = <String>[];
  bool _isNavigatingBack = false;
  int _lastHistoryLength = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _isEn = Localizations.localeOf(context).languageCode.startsWith('en');

    if (ref.read(isOfflineBypassProvider) || widget.webViewOverride != null) {
      return;
    }

    final initialUri = TeachingEvaluationPage.resolveInitialUri(
      hasWacSession: WacGateQrService.instance.hasActiveSession,
      isEn: _isEn,
    );

    if (kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await launchUrl(initialUri, mode: LaunchMode.platformDefault);
      });
      return;
    }

    final bgColor = Theme.of(context).colorScheme.surface;
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(bgColor)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) async {
            final uri = Uri.tryParse(request.url);
            if (uri == null) return NavigationDecision.prevent;
            final scheme = uri.scheme.toLowerCase();
            if (scheme == 'https' || scheme == 'about') {
              return NavigationDecision.navigate;
            }
            if (scheme == 'http') {
              await _controller?.loadRequest(uri.replace(scheme: 'https'));
              return NavigationDecision.prevent;
            }
            if (_allowedExternalSchemes.contains(scheme)) {
              try {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } catch (_) {}
            }
            return NavigationDecision.prevent;
          },
          onUrlChange: (change) {
            final url = change.url;
            if (!mounted || _isNavigatingBack || url == null) return;
            if (!TeachingEvaluationPage.isAuthUrl(url) &&
                url != 'about:blank') {
              if (_nonAuthHistory.isEmpty || _nonAuthHistory.last != url) {
                setState(() => _nonAuthHistory.add(url));
              }
            }
          },
          onPageFinished: _onPageFinished,
        ),
      );
    _controller = controller;
    controller.loadRequest(initialUri);
  }

  Future<int?> _readHistoryLength() async {
    final controller = _controller;
    if (controller == null) return null;
    try {
      final raw = await controller
          .runJavaScriptReturningResult('window.history.length');
      return int.tryParse(raw.toString());
    } catch (_) {
      return null;
    }
  }

  Future<void> _onPageFinished(String url) async {
    if (!mounted) return;

    if (_isNavigatingBack) {
      _isNavigatingBack = false;
      if (TeachingEvaluationPage.isAuthUrl(url)) {
        _popPageOrGoHome();
        return;
      }
      final historyLen = await _readHistoryLength();
      if (historyLen != null) {
        _lastHistoryLength = historyLen;
      }
      return;
    }

    if (!TeachingEvaluationPage.isAuthUrl(url) && url != 'about:blank') {
      final historyLen = await _readHistoryLength();
      if (!mounted) return;
      final isNewEntry = _nonAuthHistory.isEmpty ||
          _nonAuthHistory.last != url ||
          (historyLen != null &&
              _lastHistoryLength > 0 &&
              historyLen > _lastHistoryLength);
      if (isNewEntry) {
        setState(() => _nonAuthHistory.add(url));
      }
      if (historyLen != null) {
        _lastHistoryLength = historyLen;
      }
    }

    // Session 逾時時立即導向登入頁，不等伺服器 Refresh: 2 延遲
    final uri = Uri.tryParse(url);
    if (uri != null &&
        uri.host.toLowerCase() == 'wac.kmu.edu.tw' &&
        !TeachingEvaluationPage.isAuthUrl(url)) {
      final redirected = await _redirectIfSessionExpired();
      if (redirected) return;
    }

    await _tryWacAutoLogin(url);
  }

  Future<bool> _redirectIfSessionExpired() async {
    final controller = _controller;
    if (controller == null) return false;
    final lastRedirect = _lastTimeoutRedirectAt;
    if (lastRedirect != null &&
        DateTime.now().difference(lastRedirect) < _actionCooldown) {
      return false;
    }

    try {
      final raw = await controller.runJavaScriptReturningResult('''
        (function() {
          var t = (document.body && document.body.innerText) || '';
          return t.indexOf('Login Timeout') !== -1 || t.indexOf('連線逾時未登入') !== -1;
        })();
      ''');
      final isExpired = raw == true || raw.toString() == 'true';
      if (!isExpired) return false;
      _lastTimeoutRedirectAt = DateTime.now();
      await controller.loadRequest(
        TeachingEvaluationPage.buildLoginRedirectUri(isEn: _isEn),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _tryWacAutoLogin(String url) async {
    final controller = _controller;
    if (controller == null) return;

    final cfg = InAppWebViewPage.resolveAutoLoginConfig(
      rawUrl: url,
      credentials: ref.read(currentUserCredentialsProvider),
    );
    if (cfg == null ||
        !cfg.isValid ||
        cfg.strategy != WebAutoLoginStrategy.wac) {
      return;
    }

    final lastAttempt = _lastAutoLoginAttempt;
    if (lastAttempt != null &&
        DateTime.now().difference(lastAttempt) < _actionCooldown) {
      return;
    }

    try {
      final hasForm = await controller.runJavaScriptReturningResult('''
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

      _lastAutoLoginAttempt = DateTime.now();
      final encodedUser = jsonEncode(cfg.userId.trim());
      final encodedPwd = jsonEncode(cfg.password);
      await controller.runJavaScript('''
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
    } catch (_) {}
  }

  void _popPageOrGoHome() {
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      context.go(RoutePaths.home);
    }
  }

  Future<void> _handleBack() async {
    if (widget.canGoBackOverride != null) {
      if (widget.canGoBackOverride!.call()) {
        await widget.goBackOverride?.call();
        if (mounted) setState(() {});
        return;
      }
      _popPageOrGoHome();
      return;
    }

    final controller = _controller;
    if (controller != null &&
        _nonAuthHistory.length > 1 &&
        await controller.canGoBack()) {
      _isNavigatingBack = true;
      setState(() => _nonAuthHistory.removeLast());
      await controller.goBack();
      return;
    }
    _popPageOrGoHome();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (ref.watch(isOfflineBypassProvider)) {
      return RouteHomeBackScope(
        child: Scaffold(
          appBar: AppBar(
            leading: const AppBackButton(),
            title: Text(l10n.evaluationTitle),
          ),
          body: OfflineLockedView(featureName: l10n.evaluationTitle),
        ),
      );
    }

    final routeCanPop =
        ModalRoute.of(context)?.canPop ?? Navigator.of(context).canPop();
    final hasWebViewHistory =
        widget.canGoBackOverride?.call() ?? (_nonAuthHistory.length > 1);
    final webViewContent = widget.webViewOverride ??
        (_controller != null
            ? WebViewWidget(controller: _controller!)
            : const SizedBox.expand());

    return PopScope(
      canPop: !hasWebViewHistory && routeCanPop,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(l10n.evaluationTitle),
        ),
        body: SafeArea(
          top: false,
          child: webViewContent,
        ),
      ),
    );
  }
}
