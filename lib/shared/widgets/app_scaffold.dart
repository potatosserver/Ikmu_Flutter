// 主要 Scaffold 佈局
// 提供底部導航、抽屜、安全區域適配

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core.dart';
import '../../core/config/app_environment.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/services/update_checker_service.dart';
import '../../core/ui/responsive.dart';
import 'github_update_alert_dialog.dart';

/// 應用主 Scaffold - 底部導航 + 頁面內容
class AppScaffold extends ConsumerStatefulWidget {
  const AppScaffold({
    required this.child, super.key,
  });

  final Widget child;

  @override
  ConsumerState<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends ConsumerState<AppScaffold> {
  // 當前選中的標籤索引
  int _currentIndex = 0;
  DateTime? _lastBackPressedAt;
  final List<String> _routeHistory = <String>[];
  String? _lastLocation;
  bool _isNavigatingBack = false;

  // 主要功能頁面路由對應
  final List<_NavItem> _navItems = const [
    _NavItem(
      path: RoutePaths.home,
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      label: '首頁',
    ),
    _NavItem(
      path: RoutePaths.calendar,
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today,
      label: '行事曆',
    ),
    _NavItem(
      path: RoutePaths.schedule,
      icon: Icons.schedule_outlined,
      activeIcon: Icons.schedule,
      label: '課表',
    ),
    _NavItem(
      path: RoutePaths.irs,
      icon: Icons.quiz_outlined,
      activeIcon: Icons.quiz,
      label: 'IRS 答題',
    ),
    _NavItem(
      path: RoutePaths.settings,
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings,
      label: '設定',
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateIndexFromRoute();
        unawaited(_checkStartupUpdate());
      }
    });
  }

  /// 啟動自動檢查更新（每次 App 啟動只執行一次，依 UPDATE_CHANNEL 分流）
  Future<void> _checkStartupUpdate() async {
    if (UpdateCheckerService.hasRunStartupCheck) return;
    UpdateCheckerService.markStartupCheckDone();

    if (AppEnvironment.isWeb || AppEnvironment.isTest) return;

    // 稍作延遲，避免干擾啟動動畫或登入轉場
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    final service = UpdateCheckerService();
    try {
      if (AppEnvironment.isGooglePlay) {
        final updateInfo = await service.checkForGooglePlayUpdate();
        if (updateInfo != null && mounted) {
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
        if (!mounted || result.hasError || result.isLatest) return;
        final release =
            result.githubRelease ?? await service.getLatestGithubRelease();
        if (release != null && mounted) {
          await GithubUpdateAlertDialog.show(context, release);
        }
      }
    } catch (e) {
      debugPrint('[StartupUpdate] 自動檢查更新失敗: $e');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateIndexFromRoute();
  }

  void _updateIndexFromRoute() {
    final location = GoRouterState.of(context).matchedLocation;

    // 記錄分頁／頁面切換歷史，讓系統返回鍵能依序退回，最後回到首頁才允許退出 App
    if (_lastLocation != null && _lastLocation != location) {
      if (_isNavigatingBack) {
        _isNavigatingBack = false;
      } else if (location == RoutePaths.home) {
        _routeHistory.clear();
      } else {
        if (_routeHistory.isEmpty || _routeHistory.last != _lastLocation) {
          _routeHistory.add(_lastLocation!);
          if (_routeHistory.length > 20) {
            _routeHistory.removeAt(0);
          }
        }
      }
    }
    _lastLocation = location;

    for (int i = 0; i < _navItems.length; i++) {
      if (location.startsWith(_navItems[i].path)) {
        if (_currentIndex != i) {
          setState(() => _currentIndex = i);
        }
        break;
      }
    }
  }

  void _onTap(int index) {
    final path = _navItems[index].path;
    if (GoRouterState.of(context).matchedLocation != path) {
      context.go(path);
    }
    setState(() => _currentIndex = index);
  }

  String _localizedLabel(String path, AppLocalizations l10n) {
    switch (path) {
      case RoutePaths.home:
        return l10n.navHome;
      case RoutePaths.calendar:
        return l10n.navCalendar;
      case RoutePaths.schedule:
        return l10n.navSchedule;
      case RoutePaths.irs:
        return l10n.navIrs;
      case RoutePaths.settings:
        return l10n.navSettings;
      default:
        return '';
    }
  }

  void _handleSystemBack(BuildContext context, AppLocalizations l10n) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
      return;
    }

    final location = GoRouterState.of(context).matchedLocation;

    // 1. 優先依序退回先前瀏覽過的分頁／功能頁
    while (_routeHistory.isNotEmpty) {
      final previous = _routeHistory.removeLast();
      if (previous != location) {
        _isNavigatingBack = true;
        context.go(previous);
        return;
      }
    }

    // 2. 若歷史堆疊已空但目前不在首頁，先回到首頁，不可直接關閉 App
    if (location != RoutePaths.home) {
      _isNavigatingBack = true;
      context.go(RoutePaths.home);
      return;
    }

    // 3. 已在首頁根節點：2 秒內連按兩次返回鍵才退出 App，避免誤觸關閉
    final now = DateTime.now();
    if (_lastBackPressedAt == null ||
        now.difference(_lastBackPressedAt!) > const Duration(seconds: 2)) {
      _lastBackPressedAt = now;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.pressBackAgainToExit),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final useRail = context.useNavigationRail;
    final extendedRail = context.useExtendedNavigationRail;

    final Widget scaffold;
    if (useRail) {
      scaffold = Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: _currentIndex,
                onDestinationSelected: _onTap,
                extended: extendedRail,
                labelType: extendedRail
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                backgroundColor: theme.colorScheme.surfaceContainer,
                indicatorColor: theme.colorScheme.secondaryContainer,
                indicatorShape: const StadiumBorder(),
                selectedIconTheme: IconThemeData(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
                unselectedIconTheme: IconThemeData(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                selectedLabelTextStyle: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelTextStyle: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
                destinations: _navItems
                    .map(
                      (item) => NavigationRailDestination(
                        icon: Icon(item.icon),
                        selectedIcon: Icon(item.activeIcon),
                        label: Text(_localizedLabel(item.path, l10n)),
                      ),
                    )
                    .toList(),
              ),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
              Expanded(child: widget.child),
            ],
          ),
        ),
      );
    } else {
      scaffold = Scaffold(
        body: SafeArea(
          top: true,
          bottom: false, // NavigationBar 會處理底部安全區
          child: widget.child,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTap,
          destinations: _navItems
              .map(
                (item) => NavigationDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.activeIcon),
                  label: _localizedLabel(item.path, l10n),
                ),
              )
              .toList(),
          height: 72,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        ),
      );
    }

    return BackButtonListener(
      onBackButtonPressed: () async {
        // 若有彈窗、BottomSheet 或透過 rootNavigator push 的頁面（如內建瀏覽器／掃描頁），交由原路由處理
        if (Navigator.of(context, rootNavigator: true).canPop()) {
          return false;
        }
        // 若 GoRouter 堆疊中有子頁面（如設定子頁、公告內文），交由 GoRouter pop
        if (GoRouter.of(context).canPop()) {
          return false;
        }
        // 其餘皆處於 ShellRoute 分頁層級：由 _handleSystemBack 逐步退回至首頁，阻止直接關閉 App
        _handleSystemBack(context, l10n);
        return true;
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            _handleSystemBack(context, l10n);
          }
        },
        child: scaffold,
      ),
    );
  }
}

/// 導航項目資料類
class _NavItem {
  const _NavItem({
    required this.path,
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final String path;
  final IconData icon;
  final IconData activeIcon;
  final String label;
}