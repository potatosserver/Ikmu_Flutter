import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routing/route_paths.dart';

/// 統一的左上角返回按鈕：
/// 點擊一律直接導回首頁；系統返回鍵／返回手勢仍由 [RouteHomeBackScope] 維持原本逐層返回邏輯。
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  /// 統一導回首頁：先清除疊在 GoRouter 頁面之上的命令式路由，再呼叫 `router.go(RoutePaths.home)`。
  static void goHome(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    if (router != null) {
      rootNavigator.popUntil((route) => route.isFirst || route.settings is Page);
      router.go(RoutePaths.home);
    } else if (rootNavigator.canPop()) {
      rootNavigator.popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackButton(
      onPressed: () => goHome(context),
    );
  }
}

/// 統一的系統返回鍵／返回手勢保護（與 [AppBackButton] 同層共用）：
/// - 正常 push 進入或存在 Drawer 等局部返回狀態時，`canPop` 為 true，維持原生返回／預測性返回手勢；
/// - 若為冷啟動直接落點（導覽堆疊無法 pop），攔截系統返回並導回首頁，避免直接退出 App。
class RouteHomeBackScope extends StatelessWidget {
  const RouteHomeBackScope({
    required this.child,
    this.fallbackRoute = RoutePaths.home,
    super.key,
  });

  final Widget child;
  final String fallbackRoute;

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    final canPop = route?.canPop ?? Navigator.of(context).canPop();

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || canPop) return;
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          context.go(fallbackRoute);
        }
      },
      child: child,
    );
  }
}
