import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_environment.dart';

/// 與原生 MainActivity 共用的 MethodChannel
const MethodChannel mailShortcutMethodChannel =
    MethodChannel('com.potatossever.ikmuplus/irs_monitor');

/// 判斷目前執行環境是否支援建立高醫信箱桌面圖示
/// （僅 Android 原生支援；Web、Web 模擬器與其他平台隱藏）
bool isMailShortcutSupported({
  bool? isWeb,
  bool? isWebSimulator,
  TargetPlatform? platform,
}) {
  final web = isWeb ?? kIsWeb;
  final webSim = isWebSimulator ?? AppEnvironment.isWebSimulator;
  if (web || webSim) return false;
  final targetPlatform = platform ?? defaultTargetPlatform;
  return targetPlatform == TargetPlatform.android;
}

/// 是否於信箱抽屜顯示「建立桌面圖示」按鈕（供測試覆寫以模擬 Web 環境）
final mailShortcutSupportedProvider = Provider<bool>((ref) {
  return isMailShortcutSupported();
});

/// 呼叫 Android 原生 `ShortcutManager.requestPinShortcut` 請求建立高醫信箱桌面圖示
Future<bool> requestPinMailShortcut({
  MethodChannel channel = mailShortcutMethodChannel,
  bool? supportedOverride,
}) async {
  final supported = supportedOverride ?? isMailShortcutSupported();
  if (!supported) return false;
  try {
    return await channel.invokeMethod<bool>('pinMailShortcut') ?? false;
  } catch (_) {
    return false;
  }
}
