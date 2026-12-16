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

  // 主要功能頁面路由對應
  final List<_NavItem> _navItems = const [
    _NavItem(
      path: RoutePaths.home,
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      label: '首頁',
    ),
    _NavItem(
      path: RoutePaths.mail,
      icon: Icons.mail_outline_rounded,
      activeIcon: Icons.mail_rounded,
      label: '校園信箱',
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

  GoRouterDelegate? _routerDelegate;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final delegate = GoRouter.of(context).routerDelegate;
    if (_routerDelegate != delegate) {
      _routerDelegate?.removeListener(_onRouteChanged);
      _routerDelegate = delegate;
      _routerDelegate?.addListener(_onRouteChanged);
    }
    _updateIndexFromRoute();
  }

  @override
  void dispose() {
    _routerDelegate?.removeListener(_onRouteChanged);
    super.dispose();
  }

  void _onRouteChanged() {
    if (mounted) _updateIndexFromRoute();
  }

  String _currentLocation(BuildContext context) {
    final config = GoRouter.of(context).routerDelegate.currentConfiguration;
    if (config.isNotEmpty) {
      return config.last.matchedLocation;
    }
    return GoRouterState.of(context).matchedLocation;
  }

  void _updateIndexFromRoute() {
    final location = _currentLocation(context);
    int nextIndex = 0;
    for (int i = 1; i < _navItems.length; i++) {
      if (location.startsWith(_navItems[i].path)) {
        nextIndex = i;
        break;
      }
    }
    if (_currentIndex != nextIndex) {
      setState(() => _currentIndex = nextIndex);
    }
  }

  void _onTap(int index) {
    final path = _navItems[index].path;
    final current = _currentLocation(context);
    if (current != path) {
      if (index == 0) {
        context.go(path);
      } else if (GoRouter.of(context).canPop()) {
        context.pushReplacement(path);
      } else {
        context.push(path);
      }
    }
    setState(() => _currentIndex = index);
  }

  String _localizedLabel(String path, AppLocalizations l10n) {
    switch (path) {
      case RoutePaths.home:
        return l10n.navHome;
      case RoutePaths.mail:
        return l10n.homeActionMail;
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

    final location = _currentLocation(context);

    // 若目前不在首頁，先回到首頁，不可直接關閉 App
    if (location != RoutePaths.home) {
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
    final extendedRail = MediaQuery.sizeOf(context).width >= 1000;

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
                groupAlignment: 0.0,
                labelType: extendedRail
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                backgroundColor: theme.colorScheme.surface,
                indicatorColor: theme.colorScheme.primaryContainer,
                indicatorShape: const StadiumBorder(),
                selectedIconTheme: IconThemeData(
                  color: theme.colorScheme.onPrimaryContainer,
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
        // 若有彈窗、BottomSheet 或透過 rootNavigator push 的頁面（如信件內文／內建瀏覽器／掃描頁），
        // 直接由 rootNavigator 執行 maybePop，避免落回 GoRouterDelegate 誤 pop ShellRoute 回首頁
        final rootNav = Navigator.of(context, rootNavigator: true);
        if (rootNav.canPop()) {
          await rootNav.maybePop();
          return true;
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
        canPop: GoRouter.of(context).canPop(),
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