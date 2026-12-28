import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routing/route_paths.dart';

/// 統一的左上角返回按鈕：
/// 若導覽堆疊可 pop 則正常返回；若因系統回收重建或深層跳轉導致無法 pop，則導回首頁。
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BackButton(
      onPressed: () {
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          context.go(RoutePaths.home);
        }
      },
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
        if (didPop) return;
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
