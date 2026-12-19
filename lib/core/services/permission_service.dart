// 權限檢查與請求統一服務（參考 YouBike-Flutter 設計）
// 負責通知權限 (POST_NOTIFICATIONS) 與電池優化豁免 (IGNORE_BATTERY_OPTIMIZATIONS)

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../l10n/app_localizations.dart';

import 'notification_service.dart';

/// 權限請求結果分類
enum AppPermissionResult {
  granted,
  denied,
  permanentlyDenied,
  unavailable,
}

/// 權限略過偏好 Key
class PermissionPrefKeys {
  PermissionPrefKeys._();

  static const String skipNotification = 'skip_notification_permission';
  static const String skipBatteryOptimization = 'skip_battery_optimization_permission';
  static const String onboardingCompleted = 'permission_onboarding_completed';
}

/// 全域權限服務
class AppPermissionService {
  AppPermissionService._();
  static final AppPermissionService instance = AppPermissionService._();

  bool get _isAndroid => !kIsWeb && Platform.isAndroid;
  bool get _isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  // ── 通知權限 ──

  /// 讀取目前 OS 通知權限狀態
  Future<bool> isNotificationGranted() async {
    if (!_isMobile) return true;
    try {
      final status = await Permission.notification.status;
      return status.isGranted || status.isLimited || status.isProvisional;
    } catch (_) {
      return false;
    }
  }

  /// 請求通知權限
  Future<AppPermissionResult> requestNotification() async {
    if (!_isMobile) return AppPermissionResult.unavailable;
    try {
      if (Platform.isIOS) {
        final granted = await NotificationService.instance.requestIosPermissions();
        if (granted) return AppPermissionResult.granted;
      }
      final status = await Permission.notification.status;
      if (status.isGranted || status.isLimited || status.isProvisional) {
        return AppPermissionResult.granted;
      }
      if (status.isPermanentlyDenied) {
        return AppPermissionResult.permanentlyDenied;
      }
      final result = await Permission.notification.request();
      if (result.isGranted || result.isLimited || result.isProvisional) {
        return AppPermissionResult.granted;
      }
      if (result.isPermanentlyDenied) {
        return AppPermissionResult.permanentlyDenied;
      }
      return AppPermissionResult.denied;
    } catch (_) {
      return AppPermissionResult.unavailable;
    }
  }

  // ── 電池優化豁免權限（Android 背景偵測專用）──

  /// 讀取目前是否已豁免電池優化
  Future<bool> isBatteryOptimizationIgnored() async {
    if (!_isAndroid) return true;
    try {
      final status = await Permission.ignoreBatteryOptimizations.status;
      return status.isGranted;
    } catch (_) {
      return false;
    }
  }

  /// 請求忽略電池優化（確保 Android 背景 MQTT 偵測不被系統休眠中斷）
  Future<AppPermissionResult> requestIgnoreBatteryOptimization() async {
    if (!_isAndroid) return AppPermissionResult.unavailable;
    try {
      final status = await Permission.ignoreBatteryOptimizations.status;
      if (status.isGranted) return AppPermissionResult.granted;
      final result = await Permission.ignoreBatteryOptimizations.request();
      if (result.isGranted) return AppPermissionResult.granted;
      if (result.isPermanentlyDenied) {
        return AppPermissionResult.permanentlyDenied;
      }
      return AppPermissionResult.denied;
    } catch (_) {
      return AppPermissionResult.unavailable;
    }
  }

  /// 檢查背景偵測所需權限是否皆已就緒
  Future<bool> areBackgroundMonitorPermissionsReady() async {
    final notif = await isNotificationGranted();
    final battery = await isBatteryOptimizationIgnored();
    return notif && battery;
  }

  /// 開啟系統應用程式設定頁
  Future<bool> openSystemSettings() => openAppSettings();

  /// 顯示「權限已被永久拒絕」對話框，引導使用者前往系統設定開啟
  Future<void> showPermanentlyDeniedDialog(
    BuildContext context, {
    required String permissionName,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(
          Icons.settings_applications_outlined,
          size: 32,
          color: Theme.of(ctx).colorScheme.primary,
        ),
        title: Text(AppLocalizations.of(ctx).permNeedEnableTitle(permissionName)),
        content: Text(
          AppLocalizations.of(ctx).permNeedEnableBody(permissionName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(ctx).commonLater),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await openSystemSettings();
            },
            child: Text(AppLocalizations.of(ctx).commonOpenSettings),
          ),
        ],
      ),
    );
  }
}
