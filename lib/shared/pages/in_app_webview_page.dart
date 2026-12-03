// App 內建瀏覽器（仿 Android Chrome 頂部 Omnibar 設計、系統返回鍵聯動、網址列編輯、電腦版切換與 WAC／E-Learning 自動登入）

import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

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

class InAppWebViewPage extends StatefulWidget {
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

  @override
  State<InAppWebViewPage> createState() => _InAppWebViewPageState();
}

class _InAppWebViewPageState extends State<InAppWebViewPage> {
  static const String _desktopUserAgent =
      'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';

  late final WebViewController _controller;
  late final TextEditingController _urlController;
  final FocusNode _urlFocusNode = FocusNode();

  double _progress = 0;
  String _pageTitle = '';
  String _currentUrl = '';
  bool _canGoBack = false;
  bool _canGoForward = false;
  bool _didAttemptAutoLogin = false;
  bool _isAutoLoggingIn = false;
  bool _isEditingUrl = false;
  bool _desktopMode = false;

  @override
  void initState() {
    super.initState();
    _pageTitle = widget.title;
    _currentUrl = widget.url;
    _urlController = TextEditingController(text: widget.url);

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (!mounted) return;
            setState(() => _progress = progress / 100.0);
          },
          onPageStarted: (url) {
            if (!mounted) return;
            setState(() {
              _currentUrl = url;
              if (!_isEditingUrl) _urlController.text = url;
              _progress = 0.08;
            });
          },
          onPageFinished: (url) async {
            final title = await _controller.getTitle();
            final canBack = await _controller.canGoBack();
            final canForward = await _controller.canGoForward();
            if (!mounted) return;
            setState(() {
              _currentUrl = url;
              if (!_isEditingUrl) _urlController.text = url;
              _progress = 1.0;
              if (title != null && title.trim().isNotEmpty) {
                _pageTitle = title.trim();
              }
              _canGoBack = canBack;
              _canGoForward = canForward;
              if (_isAutoLoggingIn &&
                  !(widget.autoLogin != null &&
                      widget.autoLogin!.matchesUrl(url))) {
                _isAutoLoggingIn = false;
              }
            });

            await _tryAutoLoginIfMatched(url);
          },
          onNavigationRequest: (request) async {
            final uri = Uri.tryParse(request.url);
            if (uri == null) return NavigationDecision.prevent;
            final scheme = uri.scheme.toLowerCase();
            if (scheme == 'http' || scheme == 'https' || scheme == 'about') {
              return NavigationDecision.navigate;
            }
            // 僅允許安全外部通訊 Scheme，阻擋 file:/javascript:/intent: 等高風險 Scheme
            const allowedExternalSchemes = <String>{'mailto', 'tel', 'sms'};
            if (allowedExternalSchemes.contains(scheme)) {
              try {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } catch (_) {}
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  void dispose() {
    _urlController.dispose();
    _urlFocusNode.dispose();
    super.dispose();
  }

  Future<void> _tryAutoLoginIfMatched(String url) async {
    final cfg = widget.autoLogin;
    if (cfg == null || !cfg.isValid || _didAttemptAutoLogin) return;
    if (!cfg.matchesUrl(url)) return;

    _didAttemptAutoLogin = true;

    if (cfg.strategy == WebAutoLoginStrategy.wac) {
      await _runWacAutoLogin(cfg);
      return;
    }

    if (cfg.strategy == WebAutoLoginStrategy.elearning) {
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

  String get _displayHost {
    final uri = Uri.tryParse(_currentUrl);
    if (uri != null && uri.host.isNotEmpty) {
      return uri.host;
    }
    return _currentUrl;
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
    _stopEditingUrl();
    if (trimmed.isEmpty) return;

    final normalized = trimmed.contains('://') ? trimmed : 'https://$trimmed';
    final uri = Uri.tryParse(normalized);
    if (uri == null || uri.host.isEmpty) return;
    await _controller.loadRequest(uri);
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
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    await Clipboard.setData(ClipboardData(text: _currentUrl));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isEn ? 'Link copied' : '已複製網址'),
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
            title: Text(isEn ? 'Desktop site' : '電腦版網站'),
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
            title: Text(isEn ? 'Open in external browser' : '使用外部瀏覽器開啟'),
          ),
        ),
      ],
    );

    if (!mounted || action == null) return;
    switch (action) {
      case 'back':
        if (await _controller.canGoBack()) await _controller.goBack();
      case 'forward':
        if (await _controller.canGoForward()) await _controller.goForward();
      case 'reload':
        await _controller.reload();
      case 'copy':
        await _copyUrl();
      case 'desktop':
        await _toggleDesktopMode();
      case 'external':
        await _openExternal();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isLoading = _progress < 1.0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_isEditingUrl) {
          _stopEditingUrl();
          return;
        }
        if (await _controller.canGoBack()) {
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
        if (context.mounted) {
          Navigator.of(context).pop();
        }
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
                      height: 56,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          children: [
                            // 關閉瀏覽器按鈕
                            IconButton(
                              icon: const Icon(Icons.close_rounded, size: 22),
                              tooltip: isEn ? 'Close' : '關閉',
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                            // Chrome 圓角膠囊網址列（Omnibar）
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                height: 40,
                                decoration: BoxDecoration(
                                  color: cs.surfaceContainerHighest
                                      .withValues(alpha: 0.72),
                                  borderRadius: BorderRadius.circular(22),
                                  border: _isEditingUrl
                                      ? Border.all(color: cs.primary, width: 1.5)
                                      : null,
                                ),
                                child: _isEditingUrl
                                    ? Row(
                                        children: [
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: TextField(
                                              controller: _urlController,
                                              focusNode: _urlFocusNode,
                                              keyboardType: TextInputType.url,
                                              textInputAction: TextInputAction.go,
                                              style: theme.textTheme.bodyMedium,
                                              decoration: const InputDecoration(
                                                border: InputBorder.none,
                                                isDense: true,
                                                contentPadding: EdgeInsets.zero,
                                              ),
                                              onSubmitted: _submitUrl,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.cancel_rounded,
                                              size: 18,
                                            ),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(
                                              minWidth: 36,
                                              minHeight: 36,
                                            ),
                                            onPressed: () {
                                              if (_urlController.text.isEmpty) {
                                                _stopEditingUrl();
                                              } else {
                                                _urlController.clear();
                                              }
                                            },
                                          ),
                                        ],
                                      )
                                    : InkWell(
                                        borderRadius: BorderRadius.circular(22),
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
                                                    : Icons.public_rounded,
                                                size: 15,
                                                color: _isHttps
                                                    ? cs.onSurfaceVariant
                                                    : cs.error,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      _pageTitle.isNotEmpty
                                                          ? _pageTitle
                                                          : _displayHost,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: theme
                                                          .textTheme.labelLarge
                                                          ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        height: 1.15,
                                                      ),
                                                    ),
                                                    Text(
                                                      _displayHost,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: theme
                                                          .textTheme.labelSmall
                                                          ?.copyWith(
                                                        color:
                                                            cs.onSurfaceVariant,
                                                        fontSize: 10.5,
                                                        height: 1.15,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 2),
                            // 快速重整／停止載入
                            IconButton(
                              icon: Icon(
                                isLoading
                                    ? Icons.close_rounded
                                    : Icons.refresh_rounded,
                                size: 21,
                              ),
                              tooltip: isLoading
                                  ? (isEn ? 'Stop' : '停止')
                                  : (isEn ? 'Reload' : '重新整理'),
                              onPressed: () {
                                if (isLoading) {
                                  _controller.runJavaScript('window.stop();');
                                  setState(() => _progress = 1.0);
                                } else {
                                  _controller.reload();
                                }
                              },
                            ),
                            // Chrome 經典三點功能選單
                            Builder(
                              builder: (menuCtx) => IconButton(
                                icon: const Icon(Icons.more_vert_rounded,
                                    size: 22),
                                tooltip: isEn ? 'More options' : '更多選項',
                                onPressed: () => _showChromeMenu(menuCtx, isEn),
                              ),
                            ),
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
                            isEn
                                ? 'Signing in automatically...'
                                : '正在自動登入校務系統...',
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
            tooltip: widget.isEn ? 'Back' : '上一頁',
            enabled: widget.canGoBack,
            onTap: () => widget.onSelect('back'),
          ),
          _ChromeStripButton(
            icon: Icons.arrow_forward_rounded,
            tooltip: widget.isEn ? 'Forward' : '下一頁',
            enabled: widget.canGoForward,
            onTap: () => widget.onSelect('forward'),
          ),
          _ChromeStripButton(
            icon: Icons.refresh_rounded,
            tooltip: widget.isEn ? 'Reload' : '重新整理',
            enabled: true,
            onTap: () => widget.onSelect('reload'),
          ),
          _ChromeStripButton(
            icon: Icons.link_rounded,
            tooltip: widget.isEn ? 'Copy link' : '複製網址',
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
