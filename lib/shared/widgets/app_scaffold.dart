// 主要 Scaffold 佈局
// 提供底部導航、抽屜、安全區域適配

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core.dart';
import '../../core/config/app_environment.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/services/update_checker_service.dart';
import '../../core/ui/responsive.dart';
import '../../routing/app_router.dart' show currentRootRouteNameNotifier;
import 'github_update_alert_dialog.dart';

/// 應用主 Scaffold - 底部導航 + 頁面內容
class AppScaffold extends ConsumerStatefulWidget {
  const AppScaffold({
    required this.router,
    required this.child,
    super.key,
  });

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends ConsumerState<AppScaffold> {
  // 當前選中的標籤索引
  int _currentIndex = 0;
  bool _showNav = false;
  bool _hasTabHighlight = true;

  static const Set<String> _navVisibleRoutes = {
    RoutePaths.home,
    RoutePaths.mail,
    RoutePaths.schedule,
    RoutePaths.irs,
    RoutePaths.settings,
    RoutePaths.calendar,
    RoutePaths.news,
    RoutePaths.campusLinks,
  };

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
    widget.router.routerDelegate.addListener(_onRouteChanged);
    rootNavigatorCoveredNotifier.addListener(_onRouteChanged);
    currentRootRouteNameNotifier.addListener(_onRouteChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateIndexFromRoute();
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
  void dispose() {
    widget.router.routerDelegate.removeListener(_onRouteChanged);
    rootNavigatorCoveredNotifier.removeListener(_onRouteChanged);
    currentRootRouteNameNotifier.removeListener(_onRouteChanged);
    super.dispose();
  }

  void _onRouteChanged() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _updateIndexFromRoute();
    });
  }

  String _currentLocation() {
    final config = widget.router.routerDelegate.currentConfiguration;
    if (config.isNotEmpty) {
      return config.last.matchedLocation;
    }
    return widget.router.state.matchedLocation;
  }

  void _updateIndexFromRoute() {
    final location = _currentLocation();
    int nextIndex = 0;
    bool nextHasHighlight = location == _navItems[0].path;
    for (int i = 1; i < _navItems.length; i++) {
      if (location.startsWith(_navItems[i].path)) {
        nextIndex = i;
        nextHasHighlight = true;
        break;
      }
    }
    final nextShowNav =
        !rootNavigatorCoveredNotifier.value &&
        _navVisibleRoutes.contains(location);
    if (nextShowNav) {
      unawaited(_checkStartupUpdate());
    }
    if (_currentIndex != nextIndex ||
        _showNav != nextShowNav ||
        _hasTabHighlight != nextHasHighlight) {
      setState(() {
        _currentIndex = nextIndex;
        _showNav = nextShowNav;
        _hasTabHighlight = nextHasHighlight;
      });
    }
  }

  void _onTap(int index) {
    final path = _navItems[index].path;
    final current = _currentLocation();
    if (current != path) {
      if (index == 0) {
        widget.router.go(path);
      } else if (widget.router.canPop()) {
        widget.router.pushReplacement(path);
      } else {
        widget.router.push(path);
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

  @override
  Widget build(BuildContext context) {
    if (!_showNav) {
      return widget.child;
    }
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final useRail = context.useNavigationRail;

    final Widget scaffold;
    if (useRail) {
      scaffold = Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: _currentIndex,
                onDestinationSelected: _onTap,
                extended: false,
                useIndicator: _hasTabHighlight,
                groupAlignment: 0.0,
                labelType: NavigationRailLabelType.all,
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
                        selectedIcon: Icon(_hasTabHighlight ? item.activeIcon : item.icon),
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
          indicatorColor: _hasTabHighlight ? null : Colors.transparent,
          destinations: _navItems
              .map(
                (item) => NavigationDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(_hasTabHighlight ? item.activeIcon : item.icon),
                  label: _localizedLabel(item.path, l10n),
                ),
              )
              .toList(),
          height: 72,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        ),
      );
    }

    return scaffold;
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