// 統一的外部入口路由驗證、導航策略與延遲導航協調器
// 涵蓋：桌面課表小工具、IRS 前景服務通知、本地通知、上課提醒通知、FCM 推播與原生 Intent

import 'dart:async';

import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:go_router/go_router.dart';

import '../core/services/notification_service.dart';
import 'route_paths.dart';

/// 允許由外部 Intent、通知或 FCM 推播進入的靜態路由白名單
const Set<String> allowedEntryStaticRoutes = <String>{
  RoutePaths.home,
  RoutePaths.schedule,
  RoutePaths.grades,
  RoutePaths.irs,
  RoutePaths.irsHistory,
  RoutePaths.irsAutoDetect,
  RoutePaths.mail,
  RoutePaths.calendar,
  RoutePaths.news,
  RoutePaths.campusLinks,
  RoutePaths.settings,
  RoutePaths.settingsTheme,
  RoutePaths.settingsLanguage,
  RoutePaths.settingsClassReminders,
  RoutePaths.qrScanner,
};

/// 驗證並正規化外部傳入的目標路由；不合法或不在白名單內時回傳 null
String? normalizeEntryRoute(String? rawRoute) {
  if (rawRoute == null) return null;
  final trimmed = rawRoute.trim();
  if (trimmed.isEmpty || !trimmed.startsWith('/')) return null;
  if (trimmed.contains('://') ||
      trimmed.contains('//') ||
      trimmed.contains('..') ||
      trimmed.contains('\\') ||
      trimmed.contains('?') ||
      trimmed.contains('#')) {
    return null;
  }
  if (RegExp(r'[\s\x00-\x1F\x7F]').hasMatch(trimmed)) {
    return null;
  }

  final normalized = trimmed.length > 1 && trimmed.endsWith('/')
      ? trimmed.substring(0, trimmed.length - 1)
      : trimmed;

  if (allowedEntryStaticRoutes.contains(normalized)) {
    return normalized;
  }

  final uri = Uri.tryParse(normalized);
  if (uri == null || uri.hasScheme || uri.host.isNotEmpty) {
    return null;
  }
  final segments = uri.pathSegments;
  if (segments.length == 2 &&
      segments[0] == 'news' &&
      segments[1].isNotEmpty) {
    return '/news/${segments[1]}';
  }

  return null;
}

/// 檢查外部路由是否符合白名單
bool isAllowedEntryRoute(String? rawRoute) =>
    normalizeEntryRoute(rawRoute) != null;

/// 判斷目前所在路徑是否屬於啟動／登入／初次設定引導流程頁
bool isAuthOrBootstrapRoute(String path) {
  return path == RoutePaths.splash ||
      path == RoutePaths.login ||
      path == RoutePaths.welcome ||
      path == RoutePaths.postLoginSetup;
}

/// 取得 GoRouter 堆疊最頂層頁面的實際路徑（涵蓋 `go()` 與 `push()` 推入的頁面）
String currentRouterPath(GoRouter router) {
  final config = router.routerDelegate.currentConfiguration;
  if (config.isEmpty) return '';
  final last = config.last;
  final rawPath =
      last is ImperativeRouteMatch ? last.matches.uri.path : config.uri.path;
  if (rawPath.length > 1 && rawPath.endsWith('/')) {
    return rawPath.substring(0, rawPath.length - 1);
  }
  return rawPath;
}

/// 依統一規則執行外部入口導航（呼叫端應先確認已完成登入與初次設定）：
/// - 若目前已在相同目標頁：不重複導航，保留原堆疊。
/// - 若目前仍在啟動／登入／設定引導頁：先建立首頁底層，再 push 至目標頁（確保返回時回到首頁）。
/// - 若 App 已在首頁或任意功能頁（熱啟動）：以 push 進入目標頁，不粗暴清掉使用者原本的瀏覽堆疊。
bool navigateToEntryRoute(GoRouter router, String rawRoute) {
  final target = normalizeEntryRoute(rawRoute);
  if (target == null) return false;

  final currentPath = currentRouterPath(router);
  if (currentPath == target) {
    return false;
  }

  if (target == RoutePaths.home) {
    router.go(RoutePaths.home);
    return true;
  }

  if (isAuthOrBootstrapRoute(currentPath)) {
    router.go(RoutePaths.home);
    if (currentRouterPath(router) == RoutePaths.home) {
      unawaited(router.push(target));
    } else {
      router.go(target);
    }
    return true;
  }

  unawaited(router.push(target));
  return true;
}

/// 解析 FCM data payload 內的外部導航資訊（支援 IRS 題目目標與白名單路由）
class FcmEntryPayload {
  const FcmEntryPayload({this.route, this.irsTarget});

  final String? route;
  final IrsNotificationTarget? irsTarget;

  bool get isEmpty => route == null && irsTarget == null;
}

/// 從 FCM `RemoteMessage.data` 抽取合法的導航目標（若無則回傳空物件）
FcmEntryPayload extractFcmEntryData(Map<String, dynamic> data) {
  if (data.isEmpty) return const FcmEntryPayload();

  final irsCandidate = IrsNotificationTarget.fromJson(data);
  if (irsCandidate.isValid) {
    return FcmEntryPayload(irsTarget: irsCandidate);
  }

  final rawRoute =
      data['route']?.toString() ?? data['target_route']?.toString();
  final normalizedRoute = normalizeEntryRoute(rawRoute);
  if (normalizedRoute != null) {
    return FcmEntryPayload(route: normalizedRoute);
  }

  return const FcmEntryPayload();
}

/// 統一管理外部入口的即時導航與延遲導航（未登入／自動登入中／未完成初次設定時暫存，就緒後補發）
class EntryNavigationCoordinator {
  String? _deferredRoute;
  IrsNotificationTarget? _deferredIrsTarget;

  String? get deferredRoute => _deferredRoute;
  IrsNotificationTarget? get deferredIrsTarget => _deferredIrsTarget;
  bool get hasDeferred => _deferredRoute != null || _deferredIrsTarget != null;

  /// 處理目標路由入口（如桌面小工具 `/schedule`、上課提醒 `/schedule`、常駐通知、FCM 推播）
  bool handleTargetRoute({
    required String rawRoute,
    required bool canNavigateNow,
    required GoRouter Function() readRouter,
  }) {
    final target = normalizeEntryRoute(rawRoute);
    if (target == null) return false;

    if (canNavigateNow) {
      _deferredRoute = null;
      _deferredIrsTarget = null;
      return navigateToEntryRoute(readRouter(), target);
    }

    // 以最新一次外部入口為準，避免舊延遲目標覆蓋新操作
    _deferredRoute = target;
    _deferredIrsTarget = null;
    return false;
  }

  /// 處理 IRS 題目通知入口（含 classId / teacherNo / quid 等目標資訊）
  bool handleIrsTarget({
    required IrsNotificationTarget target,
    required bool canNavigateNow,
    required GoRouter Function() readRouter,
    required void Function(IrsNotificationTarget target) onSetIrsPendingTarget,
  }) {
    if (!target.isValid) return false;

    if (canNavigateNow) {
      _deferredIrsTarget = null;
      _deferredRoute = null;
      onSetIrsPendingTarget(target);
      navigateToEntryRoute(readRouter(), RoutePaths.irs);
      return true;
    }

    // 尚未通過登入與初次設定守衛前不提前寫入 IRS 頁面狀態，待就緒後一次交付
    _deferredIrsTarget = target;
    _deferredRoute = null;
    return false;
  }

  /// 登入狀態或初次設定狀態變更時呼叫；若已就緒且有待處理目標，於排程回呼中執行導航
  bool flushDeferred({
    required bool Function() canNavigateNow,
    required GoRouter Function() readRouter,
    required void Function(IrsNotificationTarget target) onSetIrsPendingTarget,
    void Function(VoidCallback action)? schedule,
  }) {
    if (!canNavigateNow() || !hasDeferred) return false;

    final irsTarget = _deferredIrsTarget;
    final route = _deferredRoute;
    _deferredIrsTarget = null;
    _deferredRoute = null;

    void run() {
      if (!canNavigateNow()) {
        // 若在排程期間狀態再度變為未就緒，保留原目標避免遺失
        if (!hasDeferred) {
          _deferredIrsTarget = irsTarget;
          _deferredRoute = route;
        }
        return;
      }

      if (irsTarget != null) {
        onSetIrsPendingTarget(irsTarget);
        navigateToEntryRoute(readRouter(), RoutePaths.irs);
      } else if (route != null) {
        navigateToEntryRoute(readRouter(), route);
      }
    }

    if (schedule != null) {
      schedule(run);
    } else {
      run();
    }
    return true;
  }

  void clear() {
    _deferredRoute = null;
    _deferredIrsTarget = null;
  }
}
