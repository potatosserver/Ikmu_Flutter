// 主要 Scaffold 佈局（保留啟動更新檢查，移除底部導覽列後直接回傳子頁面）

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/config/app_environment.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/update_checker_service.dart';
import '../../core/utils/logger.dart';
import 'github_update_alert_dialog.dart';

/// 應用主 Scaffold - 啟動更新檢查 + 頁面內容
class AppScaffold extends ConsumerStatefulWidget {
  const AppScaffold({
    required this.router,
    required this.child,
    this.shouldSkipStartupUpdate,
    @visibleForTesting
    this.startupUpdateDelay = const Duration(milliseconds: 1200),
    @visibleForTesting this.onRunStartupUpdateForTesting,
    super.key,
  });

  final GoRouter router;
  final Widget child;
  final bool Function()? shouldSkipStartupUpdate;
  final Duration startupUpdateDelay;
  final Future<void> Function()? onRunStartupUpdateForTesting;

  @override
  ConsumerState<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends ConsumerState<AppScaffold> {
  Timer? _startupUpdateTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _scheduleStartupUpdate();
      }
    });
  }

  @override
  void dispose() {
    _startupUpdateTimer?.cancel();
    super.dispose();
  }

  bool _isExternalEntryLaunch() {
    if (widget.shouldSkipStartupUpdate != null) {
      return widget.shouldSkipStartupUpdate!();
    }
    return NotificationService.instance.hasExternalEntry;
  }

  void _scheduleStartupUpdate() {
    if (UpdateCheckerService.hasRunStartupCheck) return;
    UpdateCheckerService.markStartupCheckDone();

    if (AppEnvironment.isWeb || AppEnvironment.isTest) return;

    if (_isExternalEntryLaunch()) {
      logger.d('[AppScaffold] 外部入口啟動，略過本次啟動更新檢查');
      return;
    }

    _startupUpdateTimer = Timer(widget.startupUpdateDelay, () {
      if (!mounted) return;
      if (_isExternalEntryLaunch()) {
        logger.d('[AppScaffold] 啟動期間偵測到外部入口，略過本次啟動更新檢查');
        return;
      }
      unawaited(widget.onRunStartupUpdateForTesting?.call() ?? _checkStartupUpdate());
    });
  }

  /// 啟動自動檢查更新（每次 App 啟動只執行一次，依 UPDATE_CHANNEL 分流）
  Future<void> _checkStartupUpdate() async {
    if (!mounted || _isExternalEntryLaunch()) return;

    final service = UpdateCheckerService();
    try {
      if (AppEnvironment.isGooglePlay) {
        final updateInfo = await service.checkForGooglePlayUpdate();
        if (updateInfo != null && mounted && !_isExternalEntryLaunch()) {
          await service.startGooglePlayUpdate(updateInfo);
        }
        return;
      }

      if (AppEnvironment.isGithub) {
        final info = await PackageInfo.fromPlatform();
        final currentVersion = info.version.split('+').first;
        final result = await service.checkForUpdate(
          currentVersion: currentVersion,
        );
        if (!mounted ||
            _isExternalEntryLaunch() ||
            result.hasError ||
            result.isLatest) {
          return;
        }
        final release =
            result.githubRelease ?? await service.getLatestGithubRelease();
        if (release != null && mounted && !_isExternalEntryLaunch()) {
          final dialogContext =
              widget.router.routerDelegate.navigatorKey.currentContext;
          if (dialogContext != null && dialogContext.mounted) {
            await GithubUpdateAlertDialog.show(dialogContext, release);
          } else {
            logger.w(
              '[AppScaffold] 無法顯示 GitHub 更新彈窗：router navigatorKey currentContext 尚未就緒',
            );
          }
        }
      }
    } catch (e, st) {
      logger.w('[AppScaffold] 啟動更新檢查失敗', error: e, stackTrace: st);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
