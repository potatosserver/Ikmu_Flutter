import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/auth/review_demo_account.dart';
import 'package:ikmu_flutter/features/campus_info/pages/qr_scanner_page.dart';
import 'package:ikmu_flutter/shared/pages/in_app_webview_page.dart';

void main() {
  group('InAppWebViewPage.isRollcallUrl', () {
    test('matches valid rollcall URLs', () {
      expect(
        InAppWebViewPage.isRollcallUrl(
          'https://wm.kmu.edu.tw/mooc/teach/rollcall/start.php?goto=abc123',
        ),
        isTrue,
      );
      expect(
        InAppWebViewPage.isRollcallUrl(
          'https://wm.kmu.edu.tw/mooc/teach/rollcall/login.php?goto=abc123',
        ),
        isTrue,
      );
      expect(
        InAppWebViewPage.isRollcallUrl(
          'http://wm.kmu.edu.tw/mooc/teach/rollcall/start.php?goto=abc123',
        ),
        isTrue,
      );
    });

    test('rejects non-rollcall and spoofed hosts', () {
      expect(
        InAppWebViewPage.isRollcallUrl('https://wm.kmu.edu.tw/moocs/#/home'),
        isFalse,
      );
      expect(
        InAppWebViewPage.isRollcallUrl(
          'https://wm.kmu.edu.tw.evil.com/mooc/teach/rollcall/start.php?goto=abc',
        ),
        isFalse,
      );
    });
  });

  group('InAppWebViewPage.normalizeElearningUserId', () {
    test('strips leading u/U only when followed by digits', () {
      expect(
        InAppWebViewPage.normalizeElearningUserId('115029028'),
        '115029028',
      );
      expect(
        InAppWebViewPage.normalizeElearningUserId('u115029028'),
        '115029028',
      );
      expect(
        InAppWebViewPage.normalizeElearningUserId(' U115029028 '),
        '115029028',
      );
      expect(
        InAppWebViewPage.normalizeElearningUserId('user_abc'),
        'user_abc',
      );
    });
  });

  group('InAppWebViewPage.resolveAutoLoginConfig for rollcall', () {
    const startUrl =
        'https://wm.kmu.edu.tw/mooc/teach/rollcall/start.php?goto=abc';
    const loginUrl =
        'https://wm.kmu.edu.tw/mooc/teach/rollcall/login.php?goto=abc';
    const moocsUrl = 'https://wm.kmu.edu.tw/moocs/#/home';

    test('returns rollcall config with normalized student ID for rollcall URLs',
        () {
      final startCfg = InAppWebViewPage.resolveAutoLoginConfig(
        rawUrl: startUrl,
        credentials: const <String, String>{
          'userId': 'u115029028',
          'password': 'secret',
        },
        isWebSimulatorOverride: false,
      );
      expect(startCfg, isNotNull);
      expect(startCfg!.strategy, WebAutoLoginStrategy.rollcall);
      expect(startCfg.userId, '115029028');
      expect(startCfg.matchesUrl(startUrl), isTrue);
      expect(startCfg.matchesUrl(loginUrl), isTrue);
      expect(startCfg.matchesUrl(moocsUrl), isFalse);

      final loginCfg = InAppWebViewPage.resolveAutoLoginConfig(
        rawUrl: loginUrl,
        credentials: const <String, String>{
          'userId': 'u115029028',
          'password': 'secret',
        },
        isWebSimulatorOverride: false,
      );
      expect(loginCfg, isNotNull);
      expect(loginCfg!.strategy, WebAutoLoginStrategy.rollcall);
      expect(loginCfg.userId, '115029028');
    });

    test('keeps elearning strategy for /moocs/#/home', () {
      final moocsCfg = InAppWebViewPage.resolveAutoLoginConfig(
        rawUrl: moocsUrl,
        credentials: const <String, String>{
          'userId': 'u115029028',
          'password': 'secret',
        },
        isWebSimulatorOverride: false,
      );
      expect(moocsCfg, isNotNull);
      expect(moocsCfg!.strategy, WebAutoLoginStrategy.elearning);
      expect(moocsCfg.userId, '115029028');
    });

    test('upgrades explicit elearning config to rollcall on rollcall URL', () {
      final upgraded = InAppWebViewPage.resolveAutoLoginConfig(
        rawUrl: loginUrl,
        explicit: const WebAutoLoginConfig(
          allowedHost: 'wm.kmu.edu.tw',
          requiredPathPrefix: '',
          userId: 'u115029028',
          password: 'secret',
          strategy: WebAutoLoginStrategy.elearning,
        ),
        isWebSimulatorOverride: false,
      );
      expect(upgraded, isNotNull);
      expect(upgraded!.strategy, WebAutoLoginStrategy.rollcall);
      expect(upgraded.userId, '115029028');
    });

    test('treats wm.kmu.edu.tw/login.php as rollcall with normalized student ID',
        () {
      const wmLoginUrl = 'https://wm.kmu.edu.tw/login.php';
      final cfg = InAppWebViewPage.resolveAutoLoginConfig(
        rawUrl: wmLoginUrl,
        credentials: const <String, String>{
          'userId': 'u115029028',
          'password': 'secret',
        },
        isWebSimulatorOverride: false,
      );
      expect(cfg, isNotNull);
      expect(cfg!.strategy, WebAutoLoginStrategy.rollcall);
      expect(cfg.userId, '115029028');
      expect(cfg.matchesUrl(wmLoginUrl), isTrue);
    });

    test('returns null for demo account and web simulator', () {
      expect(
        InAppWebViewPage.resolveAutoLoginConfig(
          rawUrl: startUrl,
          credentials: const <String, String>{
            'userId': ReviewDemoAccount.demoStudentId,
            'password': ReviewDemoAccount.password,
          },
          isWebSimulatorOverride: false,
        ),
        isNull,
      );
      expect(
        InAppWebViewPage.resolveAutoLoginConfig(
          rawUrl: startUrl,
          credentials: const <String, String>{
            'userId': '115029028',
            'password': 'secret',
          },
          isWebSimulatorOverride: true,
        ),
        isNull,
      );
    });
  });

  group('QrScannerPage.resolveAutoLoginForScannedUri', () {
    test('handles https and http rollcall URLs with rollcall strategy', () {
      const startHttps =
          'https://wm.kmu.edu.tw/mooc/teach/rollcall/start.php?goto=abc';
      const startHttp =
          'http://wm.kmu.edu.tw/mooc/teach/rollcall/start.php?goto=abc';
      const loginHttps =
          'https://wm.kmu.edu.tw/mooc/teach/rollcall/login.php?goto=abc';

      for (final raw in <String>[startHttps, startHttp]) {
        final cfg = QrScannerPage.resolveAutoLoginForScannedUri(
          Uri.parse(raw),
          userId: 'u115029028',
          password: 'secret',
          canAutoLogin: true,
        );
        expect(cfg, isNotNull);
        expect(cfg!.strategy, WebAutoLoginStrategy.rollcall);
        expect(cfg.userId, '115029028');
        expect(cfg.matchesUrl(startHttps), isTrue);
        expect(cfg.matchesUrl(loginHttps), isTrue);
      }
    });
  });

  group('InAppWebViewPage rollcall helpers', () {
    test('buildRollcallAutoLoginScript strips u prefix and skips modal click',
        () {
      final script = InAppWebViewPage.buildRollcallAutoLoginScript(
        userId: 'u115029028',
        password: 'secret',
      );
      expect(script, contains('"115029028"'));
      expect(script, isNot(contains('"u115029028"')));
      expect(script, contains('loginForm'));
      expect(script, contains('#username, input[name="username"]'));
      expect(script, contains('#password, input[name="password"]'));
      expect(script, contains('window.doLogin'));
      expect(script, contains('.button-login'));
      expect(script, contains('hasVisibleCaptcha'));
      expect(script, contains('hasVisibleAlert'));
      expect(script, contains('disabledbutton'));
      expect(script, isNot(contains('clickedLoginBtn')));
      expect(script, contains("return 'filled'"));
      expect(script, contains("return 'not_ready'"));
      expect(script, contains("return 'already_done'"));
      expect(script, contains("return 'captcha'"));
      expect(script, contains("return 'alert'"));
      expect(script, contains('form.submit()'));
      expect(script, contains('__ikmuRollcallDone'));
    });

    test('resolveAutoLoginOverlayStrategy uses rollcall label on rollcall URL',
        () {
      expect(
        InAppWebViewPage.resolveAutoLoginOverlayStrategy(
          activeStrategy: null,
          currentUrl:
              'https://wm.kmu.edu.tw/mooc/teach/rollcall/login.php?goto=abc',
        ),
        WebAutoLoginStrategy.rollcall,
      );
      expect(
        InAppWebViewPage.resolveAutoLoginOverlayStrategy(
          activeStrategy: WebAutoLoginStrategy.rollcall,
          currentUrl: 'https://wm.kmu.edu.tw/mooc/teach/rollcall/start.php',
        ),
        WebAutoLoginStrategy.rollcall,
      );
      expect(
        InAppWebViewPage.resolveAutoLoginOverlayStrategy(
          activeStrategy: WebAutoLoginStrategy.elearning,
          currentUrl: 'https://wm.kmu.edu.tw/moocs/#/home',
        ),
        WebAutoLoginStrategy.elearning,
      );
      expect(
        InAppWebViewPage.resolveAutoLoginOverlayStrategy(
          activeStrategy: WebAutoLoginStrategy.wac,
          currentUrl: 'https://wac.kmu.edu.tw/loginnew.php',
        ),
        WebAutoLoginStrategy.wac,
      );
    });

    test('resolveRetryUrlAfterError keeps rollcall URL on connection lost', () {
      const startUrl =
          'https://wm.kmu.edu.tw/mooc/teach/rollcall/start.php?goto=abc';
      const loginUrl =
          'https://wm.kmu.edu.tw/mooc/teach/rollcall/login.php?goto=abc';
      expect(
        InAppWebViewPage.resolveRetryUrlAfterError(
          errorUrl: 'chrome-error://chromewebdata/',
          currentUrl: 'https://wm.kmu.edu.tw/moocs/#/home',
          lastRollcallUrl: startUrl,
          isRollcallSession: true,
        ),
        startUrl,
      );
      expect(
        InAppWebViewPage.resolveRetryUrlAfterError(
          errorUrl: 'https://wm.kmu.edu.tw/moocs/#/home',
          currentUrl: startUrl,
          lastRollcallUrl: startUrl,
          isRollcallSession: true,
        ),
        startUrl,
      );
      expect(
        InAppWebViewPage.resolveRetryUrlAfterError(
          errorUrl: loginUrl,
          currentUrl: 'https://wm.kmu.edu.tw/moocs/#/home',
          lastRollcallUrl: loginUrl,
          isRollcallSession: true,
          initialRollcallUrl: startUrl,
        ),
        startUrl,
      );
    });

    test('isRollcallLoginUrl matches login pages and rejects start/home pages',
        () {
      expect(
        InAppWebViewPage.isRollcallLoginUrl('https://wm.kmu.edu.tw/login.php'),
        isTrue,
      );
      expect(
        InAppWebViewPage.isRollcallLoginUrl(
          'https://wm.kmu.edu.tw/mooc/teach/rollcall/login.php?goto=abc',
        ),
        isTrue,
      );
      expect(
        InAppWebViewPage.isRollcallLoginUrl(
          'https://wm.kmu.edu.tw/mooc/teach/rollcall/start.php?goto=abc',
        ),
        isFalse,
      );
      expect(
        InAppWebViewPage.isRollcallLoginUrl(
          'https://wm.kmu.edu.tw/moocs/#/home',
        ),
        isFalse,
      );
    });

    test('isElearningHomeRedirectUrl detects home redirects accurately', () {
      for (final url in const <String>[
        'https://wm.kmu.edu.tw/',
        'https://wm.kmu.edu.tw/index.php',
        'https://wm.kmu.edu.tw/mooc/index.php',
        'https://wm.kmu.edu.tw/moocs/#/home',
        'https://wm.kmu.edu.tw/learn/index.php',
      ]) {
        expect(InAppWebViewPage.isElearningHomeRedirectUrl(url), isTrue,
            reason: url);
      }
      for (final url in const <String>[
        'https://wm.kmu.edu.tw/mooc/teach/rollcall/start.php?goto=abc',
        'https://wm.kmu.edu.tw/login.php',
      ]) {
        expect(InAppWebViewPage.isElearningHomeRedirectUrl(url), isFalse,
            reason: url);
      }
    });

    test(
        'shouldInterceptNavigationRequests disables interception for rollcall',
        () {
      expect(
        InAppWebViewPage.shouldInterceptNavigationRequests(
          isRollcallSession: true,
        ),
        isFalse,
      );
      expect(
        InAppWebViewPage.shouldInterceptNavigationRequests(
          isRollcallSession: false,
        ),
        isTrue,
      );
    });

    test('shouldAutoRetryMainFrameError retries only transient rollcall errors',
        () {
      expect(
        InAppWebViewPage.shouldAutoRetryMainFrameError(
          isRollcallSession: true,
          errorDescription: 'net::ERR_CONNECTION_RESET',
          retryCount: 0,
        ),
        isTrue,
      );
      expect(
        InAppWebViewPage.shouldAutoRetryMainFrameError(
          isRollcallSession: true,
          errorDescription: 'net::ERR_ABORTED',
          retryCount: 0,
        ),
        isFalse,
      );
      expect(
        InAppWebViewPage.shouldAutoRetryMainFrameError(
          isRollcallSession: true,
          errorDescription: 'net::ERR_CONNECTION_RESET',
          retryCount: 3,
        ),
        isFalse,
      );
      expect(
        InAppWebViewPage.shouldAutoRetryMainFrameError(
          isRollcallSession: false,
          errorDescription: 'net::ERR_CONNECTION_RESET',
          retryCount: 0,
        ),
        isFalse,
      );
    });

    test('rollcallRetryDelay starts at 350ms and caps at 1800ms', () {
      expect(
        InAppWebViewPage.rollcallRetryDelay(0),
        const Duration(milliseconds: 350),
      );
      expect(
        InAppWebViewPage.rollcallRetryDelay(1),
        const Duration(milliseconds: 350),
      );
      expect(
        InAppWebViewPage.rollcallRetryDelay(2),
        const Duration(milliseconds: 700),
      );
      expect(
        InAppWebViewPage.rollcallRetryDelay(3),
        const Duration(milliseconds: 1050),
      );
      expect(
        InAppWebViewPage.rollcallRetryDelay(10),
        const Duration(milliseconds: 1800),
      );
    });

    test('shouldBounceBackToRollcall respects manual navigation and bounce cap',
        () {
      const startUrl =
          'https://wm.kmu.edu.tw/mooc/teach/rollcall/start.php?goto=abc';
      expect(
        InAppWebViewPage.shouldBounceBackToRollcall(
          isRollcallSession: true,
          userNavigatedManually: false,
          targetUrl: 'https://wm.kmu.edu.tw/moocs/#/home',
          initialRollcallUrl: startUrl,
          bounceCount: 0,
        ),
        isTrue,
      );
      expect(
        InAppWebViewPage.shouldBounceBackToRollcall(
          isRollcallSession: true,
          userNavigatedManually: true,
          targetUrl: 'https://wm.kmu.edu.tw/moocs/#/home',
          initialRollcallUrl: startUrl,
          bounceCount: 0,
        ),
        isFalse,
      );
      expect(
        InAppWebViewPage.shouldBounceBackToRollcall(
          isRollcallSession: true,
          userNavigatedManually: false,
          targetUrl: 'https://wm.kmu.edu.tw/moocs/#/home',
          initialRollcallUrl: startUrl,
          bounceCount: 2,
        ),
        isFalse,
      );
      expect(
        InAppWebViewPage.shouldBounceBackToRollcall(
          isRollcallSession: true,
          userNavigatedManually: false,
          targetUrl: startUrl,
          initialRollcallUrl: startUrl,
          bounceCount: 0,
        ),
        isFalse,
      );
    });
  });
}
